import type { User } from '../contract/schemas';
import { hashPassword } from '../lib/password';
import type { Account, AuthRepository } from '../modules/auth/auth.repository';
import { hashToken } from '../modules/auth/auth.service';

const user: User = { id: 'usr_demo', name: 'Pengguna Demo', email: 'demo@example.com' };

/** Akun tiruan di memori, dipakai kalau DATABASE_URL kosong. */
export class MockAuthRepository implements AuthRepository {
  private readonly passwordHash = hashPassword('demo');
  private readonly tokens = new Set([hashToken('token-tiruan')]);

  async findAccount(email: string): Promise<Account | null> {
    return email === user.email ? { ...user, passwordHash: await this.passwordHash } : null;
  }

  async saveSession(tokenHash: string): Promise<void> {
    this.tokens.add(tokenHash);
  }

  async findSessionUser(tokenHash: string): Promise<User | null> {
    return this.tokens.has(tokenHash) ? user : null;
  }
}
