import { createCipheriv, createDecipheriv, createHash, randomBytes } from 'node:crypto';
import type { Pool } from 'pg';
import type { Connection } from '../../contract/schemas';
import type { Env } from '../../config/env';
import { AppError } from '../../lib/errors';

const gmailScopes = [
  'openid',
  'email',
  'https://www.googleapis.com/auth/gmail.send',
];

type StoredToken = {
  access_token: string;
  refresh_token?: string;
  expiry_date?: number;
  token_type?: string;
};

type EmailPreview = { from: string; to: string; subject: string; body: string };

type ConnectionRow = {
  accountEmail: string;
  encryptedToken: string;
  scopes: string;
};

const toConnection = (row: ConnectionRow | undefined): Connection =>
  row
    ? {
        provider: 'email',
        status: 'connected',
        mode: 'live',
        accountEmail: row.accountEmail,
        scopes: row.scopes.split(' ').filter(Boolean),
      }
    : {
        provider: 'email',
        status: 'disconnected',
        mode: 'demo',
        accountEmail: null,
        scopes: [],
      };

export class ConnectionRepository {
  constructor(
    private readonly pool: Pool,
    private readonly env: Env,
  ) {}

  async get(userId: string): Promise<Connection> {
    const { rows } = await this.pool.query<ConnectionRow>(
      `select account_email as "accountEmail", encrypted_token as "encryptedToken", scopes
       from connections where user_id = $1 and provider = 'email'`,
      [userId],
    );
    return toConnection(rows[0]);
  }

  async authorize(userId: string): Promise<string> {
    this.requireOAuthConfig();
    const state = randomBytes(32).toString('base64url');
    await this.pool.query(
      `delete from oauth_states where expires_at < now();
       insert into oauth_states (state_hash, user_id, expires_at)
       values ($1, $2, now() + interval '10 minutes')`,
      [hashState(state), userId],
    );
    const url = new URL('https://accounts.google.com/o/oauth2/v2/auth');
    url.searchParams.set('client_id', this.env.GMAIL_CLIENT_ID!);
    url.searchParams.set('redirect_uri', this.env.GMAIL_REDIRECT_URI!);
    url.searchParams.set('response_type', 'code');
    url.searchParams.set('access_type', 'offline');
    url.searchParams.set('prompt', 'consent');
    url.searchParams.set('scope', gmailScopes.join(' '));
    url.searchParams.set('state', state);
    return url.toString();
  }

  async callback(code: string, state: string): Promise<string> {
    this.requireOAuthConfig();
    const { rows } = await this.pool.query<{ userId: string }>(
      `delete from oauth_states where state_hash = $1 and expires_at > now()
       returning user_id as "userId"`,
      [hashState(state)],
    );
    if (!rows[0]) throw new AppError('UNAUTHORIZED', 'Sesi izin Gmail sudah kedaluwarsa.');

    const tokenResponse = await fetch('https://oauth2.googleapis.com/token', {
      method: 'POST',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        code,
        client_id: this.env.GMAIL_CLIENT_ID!,
        client_secret: this.env.GMAIL_CLIENT_SECRET!,
        redirect_uri: this.env.GMAIL_REDIRECT_URI!,
        grant_type: 'authorization_code',
      }),
    });
    if (!tokenResponse.ok) throw new AppError('CONFLICT', 'Google menolak izin Gmail.');
    const token = (await tokenResponse.json()) as {
      access_token?: string;
      refresh_token?: string;
      expires_in?: number;
      token_type?: string;
    };
    if (!token.access_token) throw new AppError('CONFLICT', 'Google tidak mengembalikan token Gmail.');

    const profileResponse = await fetch('https://openidconnect.googleapis.com/v1/userinfo', {
      headers: { authorization: `Bearer ${token.access_token}` },
    });
    if (!profileResponse.ok) throw new AppError('CONFLICT', 'Email akun Google tidak bisa dibaca.');
    const profile = (await profileResponse.json()) as { email?: string };
    if (!profile.email) throw new AppError('CONFLICT', 'Google tidak mengembalikan alamat email.');
    const stored: StoredToken = {
      access_token: token.access_token,
      refresh_token: token.refresh_token,
      expiry_date: token.expires_in ? Date.now() + token.expires_in * 1000 : undefined,
      token_type: token.token_type,
    };
    await this.pool.query(
      `insert into connections (user_id, provider, account_email, encrypted_token, scopes)
       values ($1, 'email', $2, $3, $4)
       on conflict (user_id, provider) do update set account_email = excluded.account_email,
         encrypted_token = excluded.encrypted_token, scopes = excluded.scopes`,
      [rows[0].userId, profile.email, this.encrypt(stored), gmailScopes.join(' ')],
    );
    return this.redirect('connected');
  }

  async disconnect(userId: string): Promise<Connection> {
    const { rows } = await this.pool.query<{ encryptedToken: string }>(
      `select encrypted_token as "encryptedToken" from connections
       where user_id = $1 and provider = 'email'`,
      [userId],
    );
    if (rows[0]) {
      try {
        const token = this.decrypt(rows[0].encryptedToken);
        await fetch('https://oauth2.googleapis.com/revoke', {
          method: 'POST',
          headers: { 'content-type': 'application/x-www-form-urlencoded' },
          body: new URLSearchParams({ token: token.refresh_token ?? token.access_token }),
        });
      } catch {
        // Local deletion still succeeds when Google is temporarily unavailable.
      }
    }
    await this.pool.query(`delete from connections where user_id = $1 and provider = 'email'`, [userId]);
    return toConnection(undefined);
  }

  async accessToken(userId: string): Promise<string | null> {
    const { rows } = await this.pool.query<Pick<ConnectionRow, 'encryptedToken'>>(
      `select encrypted_token as "encryptedToken" from connections
       where user_id = $1 and provider = 'email'`,
      [userId],
    );
    if (!rows[0]) return null;
    const token = this.decrypt(rows[0].encryptedToken);
    if (token.expiry_date && token.expiry_date < Date.now() + 60_000 && token.refresh_token) {
      return this.refresh(userId, token);
    }
    return token.access_token;
  }

  async sendEmail(userId: string, preview: EmailPreview): Promise<{
    mode: 'demo' | 'live';
    status: 'succeeded' | 'failed';
    message: string;
  }> {
    const { rows } = await this.pool.query<{ accountEmail: string }>(
      `select account_email as "accountEmail" from connections
       where user_id = $1 and provider = 'email'`,
      [userId],
    );
    const accessToken = await this.accessToken(userId);
    if (!accessToken) {
      return {
        mode: 'demo',
        status: 'succeeded',
        message: 'Simulasi: tidak ada email yang dikirim.',
      };
    }
    const sender = rows[0]?.accountEmail ?? preview.from;
    const mime = [
      `From: ${sender}`,
      `To: ${preview.to}`,
      `Subject: ${preview.subject}`,
      'Content-Type: text/plain; charset=UTF-8',
      '',
      preview.body,
    ].join('\r\n');
    const response = await fetch('https://gmail.googleapis.com/gmail/v1/users/me/messages/send', {
      method: 'POST',
      headers: {
        authorization: `Bearer ${accessToken}`,
        'content-type': 'application/json',
      },
      body: JSON.stringify({ raw: Buffer.from(mime, 'utf8').toString('base64url') }),
    });
    if (!response.ok) {
      const detail = await response.text().catch(() => '');
      return {
        mode: 'live',
        status: 'failed',
        message: detail.slice(0, 300) || 'Gmail menolak pengiriman email.',
      };
    }
    return { mode: 'live', status: 'succeeded', message: 'Email berhasil dikirim melalui Gmail.' };
  }

  private async refresh(userId: string, current: StoredToken): Promise<string> {
    this.requireOAuthConfig();
    const response = await fetch('https://oauth2.googleapis.com/token', {
      method: 'POST',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        client_id: this.env.GMAIL_CLIENT_ID!,
        client_secret: this.env.GMAIL_CLIENT_SECRET!,
        refresh_token: current.refresh_token!,
        grant_type: 'refresh_token',
      }),
    });
    if (!response.ok) throw new AppError('UNAUTHORIZED', 'Sesi Gmail kedaluwarsa. Hubungkan ulang Gmail.');
    const next = (await response.json()) as { access_token?: string; expires_in?: number };
    if (!next.access_token) throw new AppError('UNAUTHORIZED', 'Token Gmail tidak bisa diperbarui.');
    const stored = {
      ...current,
      access_token: next.access_token,
      expiry_date: next.expires_in ? Date.now() + next.expires_in * 1000 : undefined,
    };
    await this.pool.query(
      `update connections set encrypted_token = $2 where user_id = $1 and provider = 'email'`,
      [userId, this.encrypt(stored)],
    );
    return next.access_token;
  }

  private requireOAuthConfig(): void {
    if (!this.env.GMAIL_CLIENT_ID || !this.env.GMAIL_CLIENT_SECRET || !this.env.GMAIL_REDIRECT_URI) {
      throw new AppError('CONFLICT', 'OAuth Gmail belum dikonfigurasi di server.');
    }
    if (!this.env.OAUTH_ENCRYPTION_KEY) {
      throw new AppError('CONFLICT', 'Kunci enkripsi OAuth belum dikonfigurasi di server.');
    }
  }

  private encrypt(value: StoredToken): string {
    const key = this.key();
    const iv = randomBytes(12);
    const cipher = createCipheriv('aes-256-gcm', key, iv);
    const data = Buffer.concat([cipher.update(JSON.stringify(value), 'utf8'), cipher.final()]);
    return [iv.toString('base64url'), cipher.getAuthTag().toString('base64url'), data.toString('base64url')].join('.');
  }

  private decrypt(value: string): StoredToken {
    try {
      const [ivText, tagText, dataText] = value.split('.');
      const decipher = createDecipheriv('aes-256-gcm', this.key(), Buffer.from(ivText!, 'base64url'));
      decipher.setAuthTag(Buffer.from(tagText!, 'base64url'));
      return JSON.parse(Buffer.concat([decipher.update(Buffer.from(dataText!, 'base64url')), decipher.final()]).toString('utf8')) as StoredToken;
    } catch {
      throw new AppError('INTERNAL', 'Token Gmail tersimpan tidak bisa dibaca.');
    }
  }

  private key(): Buffer {
    const key = Buffer.from(this.env.OAUTH_ENCRYPTION_KEY ?? '', 'base64');
    if (key.length !== 32) throw new AppError('INTERNAL', 'Kunci enkripsi OAuth harus berukuran 32 byte.');
    return key;
  }

  private redirect(status: 'connected' | 'error'): string {
    const url = new URL(this.env.APP_OAUTH_REDIRECT_URI);
    url.searchParams.set('provider', 'email');
    url.searchParams.set('status', status);
    return url.toString();
  }
}

export const hashState = (state: string) => createHash('sha256').update(state).digest('hex');
