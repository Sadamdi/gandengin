import { createHash, randomBytes } from 'node:crypto';
import type { RegisterRequest, User } from '../../contract/schemas';
import { AppError } from '../../lib/errors';
import { newId } from '../../lib/ids';
import { hashPassword, verifyPassword } from '../../lib/password';
import { RateLimit } from '../../lib/rateLimit';
import type { Account, AuthRepository } from './auth.repository';

const DAY_MS = 24 * 60 * 60 * 1000;
const SESSION_MS = 30 * DAY_MS;
const GUEST_MS = 7 * DAY_MS;

type Session = { token: string; user: User };

export const hashToken = (token: string) => createHash('sha256').update(token).digest('hex');
const newSecret = () => randomBytes(32).toString('base64url');
const readToken = (header: string | undefined) => /^Bearer (\S+)$/.exec(header ?? '')?.[1];

export class AuthService {
  private readonly failures = new RateLimit(
    10,
    15 * 60 * 1000,
    'Terlalu banyak percobaan. Coba lagi 15 menit lagi.',
  );
  /** Menahan satu jaringan yang mencoba banyak email sekaligus. */
  private readonly networkAttempts = new RateLimit(
    100,
    15 * 60 * 1000,
    'Terlalu banyak percobaan dari jaringan ini. Coba lagi 15 menit lagi.',
  );
  private readonly newAccounts = new RateLimit(
    20,
    60 * 60 * 1000,
    'Terlalu banyak akun baru dari jaringan ini. Coba lagi satu jam lagi.',
  );
  /** Dipakai saat email tidak dikenal, supaya lama jawabannya sama. */
  private readonly decoy = hashPassword(newSecret());

  constructor(private readonly repository: AuthRepository) {}

  async login(emailInput: string, password: string, ip: string): Promise<Session> {
    const email = emailInput.toLowerCase();
    // Per alamat IP, supaya orang lain tidak bisa mengunci akun ini.
    const key = `${ip}|${email}`;
    this.failures.check(key);
    this.networkAttempts.check(ip);
    // Dihitung sebelum sandi diperiksa, supaya percobaan serentak tidak lolos.
    this.failures.count(key);
    this.networkAttempts.count(ip);
    const account = await this.repository.findAccount(email);
    const valid = await verifyPassword(password, account?.passwordHash ?? (await this.decoy));
    if (!account || !valid) {
      throw new AppError('UNAUTHORIZED', 'Email atau kata sandi salah.');
    }
    this.failures.reset(key);
    return this.openSession(account);
  }

  async register({ name, email, password }: RegisterRequest, ip: string): Promise<Session> {
    return this.createAccount({ name, email: email.toLowerCase(), expiresAt: null }, password, ip);
  }

  /** Akun coba tidak punya sandi yang diketahui siapa pun, jadi hanya bisa dipakai lewat sesi ini. */
  async createGuest(name: string, ip: string): Promise<Session> {
    const expiresAt = new Date(Date.now() + GUEST_MS).toISOString();
    return this.createAccount({ name, email: `${newId('coba')}@example.com`, expiresAt }, newSecret(), ip);
  }

  async logout(header: string | undefined): Promise<void> {
    const token = readToken(header);
    if (token) await this.repository.deleteSession(hashToken(token));
  }

  async deleteAccount({ id }: User): Promise<void> {
    await this.repository.deleteAccount(id);
  }

  async authenticate(header: string | undefined): Promise<User> {
    const token = readToken(header);
    const user = token ? await this.repository.findSessionUser(hashToken(token)) : null;
    if (!user) throw new AppError('UNAUTHORIZED', 'Silakan masuk dulu.');
    return user;
  }

  private async createAccount(profile: Omit<User, 'id'>, password: string, ip: string) {
    this.newAccounts.check(ip);
    this.newAccounts.count(ip);
    const account: Account = {
      ...profile,
      id: newId('usr'),
      passwordHash: await hashPassword(password),
    };
    if (!(await this.repository.createAccount(account))) {
      throw new AppError('CONFLICT', 'Email ini sudah terdaftar. Silakan masuk.');
    }
    return this.openSession(account);
  }

  private async openSession({ id, name, email, expiresAt }: User): Promise<Session> {
    const token = newSecret();
    const end = expiresAt ? new Date(expiresAt) : new Date(Date.now() + SESSION_MS);
    await this.repository.saveSession(hashToken(token), id, end);
    return { token, user: { id, name, email, expiresAt } };
  }
}
