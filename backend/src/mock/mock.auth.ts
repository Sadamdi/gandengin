import type { User } from '../contract/schemas';
import { hashPassword } from '../lib/password';
import type { Account, AuthRepository } from '../modules/auth/auth.repository';
import { hashToken } from '../modules/auth/auth.service';

const demo: User = {
  id: 'usr_demo',
  name: 'Pengguna Demo',
  email: 'demo@example.com',
  expiresAt: null,
};

/** Akun tiruan di memori, dipakai kalau DATABASE_URL kosong. Semua akun melihat data tiruan yang sama. */
export class MockAuthRepository implements AuthRepository {
  private readonly accounts = new Map<string, Account>();
  private readonly sessions = new Map([[hashToken('token-tiruan'), demo.id]]);
  private readonly ready = hashPassword('demo').then((passwordHash) => {
    this.accounts.set(demo.email, { ...demo, passwordHash });
  });

  async findAccount(email: string): Promise<Account | null> {
    await this.ready;
    return this.accounts.get(email) ?? null;
  }

  async createAccount(account: Account): Promise<boolean> {
    await this.ready;
    if (this.accounts.has(account.email)) return false;
    this.accounts.set(account.email, account);
    return true;
  }

  async deleteAccount(userId: string): Promise<void> {
    for (const [email, account] of this.accounts) {
      if (account.id === userId) this.accounts.delete(email);
    }
  }

  async saveSession(tokenHash: string, userId: string): Promise<void> {
    this.sessions.set(tokenHash, userId);
  }

  async deleteSession(tokenHash: string): Promise<void> {
    this.sessions.delete(tokenHash);
  }

  async findSessionUser(tokenHash: string): Promise<User | null> {
    await this.ready;
    const id = this.sessions.get(tokenHash);
    const account = [...this.accounts.values()].find((item) => item.id === id);
    if (!account) return null;
    const { passwordHash: _, ...user } = account;
    return user;
  }
}
