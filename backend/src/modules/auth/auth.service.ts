import { createHash, randomBytes } from 'node:crypto';
import type { User } from '../../contract/schemas';
import { AppError } from '../../lib/errors';
import { hashPassword, verifyPassword } from '../../lib/password';
import type { AuthRepository } from './auth.repository';

const SESSION_MS = 30 * 24 * 60 * 60 * 1000;
const WINDOW_MS = 15 * 60 * 1000;
const MAX_FAILURES = 10;

export const hashToken = (token: string) => createHash('sha256').update(token).digest('hex');

export class AuthService {
  private readonly failures = new Map<string, { count: number; until: number }>();
  /** Dipakai saat email tidak dikenal, supaya lama jawabannya sama. */
  private readonly decoy = hashPassword(randomBytes(16).toString('hex'));

  constructor(private readonly repository: AuthRepository) {}

  async login(emailInput: string, password: string, ip: string): Promise<{ token: string; user: User }> {
    const email = emailInput.toLowerCase();
    // Per alamat IP, supaya orang lain tidak bisa mengunci akun demo.
    const key = `${ip}|${email}`;
    this.checkLimit(key);
    const account = await this.repository.findAccount(email);
    const valid = await verifyPassword(password, account?.passwordHash ?? (await this.decoy));
    if (!account || !valid) {
      this.recordFailure(key);
      throw new AppError('UNAUTHORIZED', 'Email atau kata sandi salah.');
    }
    this.failures.delete(key);
    const token = randomBytes(32).toString('base64url');
    await this.repository.saveSession(hashToken(token), account.id, new Date(Date.now() + SESSION_MS));
    return { token, user: { id: account.id, name: account.name, email: account.email } };
  }

  async authenticate(header: string | undefined): Promise<User> {
    const token = /^Bearer (\S+)$/.exec(header ?? '')?.[1];
    const user = token ? await this.repository.findSessionUser(hashToken(token)) : null;
    if (!user) throw new AppError('UNAUTHORIZED', 'Silakan masuk dulu.');
    return user;
  }

  private checkLimit(key: string) {
    const entry = this.failures.get(key);
    if (entry && entry.until > Date.now() && entry.count >= MAX_FAILURES) {
      throw new AppError('RATE_LIMITED', 'Terlalu banyak percobaan. Coba lagi 15 menit lagi.');
    }
  }

  private recordFailure(key: string) {
    const now = Date.now();
    for (const [old, entry] of this.failures) if (entry.until <= now) this.failures.delete(old);
    const entry = this.failures.get(key) ?? { count: 0, until: now + WINDOW_MS };
    this.failures.set(key, { ...entry, count: entry.count + 1 });
  }
}
