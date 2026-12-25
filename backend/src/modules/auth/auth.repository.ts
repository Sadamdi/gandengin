import type { Pool } from 'pg';
import type { User } from '../../contract/schemas';

export interface Account extends User {
  passwordHash: string;
}

export interface AuthRepository {
  findAccount(email: string): Promise<Account | null>;
  saveSession(tokenHash: string, userId: string, expiresAt: Date): Promise<void>;
  findSessionUser(tokenHash: string): Promise<User | null>;
}

export class PostgresAuthRepository implements AuthRepository {
  constructor(private readonly pool: Pool) {}

  async findAccount(email: string): Promise<Account | null> {
    const { rows } = await this.pool.query<Account>(
      'select id, name, email, password_hash as "passwordHash" from users where email = $1',
      [email],
    );
    return rows[0] ?? null;
  }

  async saveSession(tokenHash: string, userId: string, expiresAt: Date): Promise<void> {
    await this.pool.query('delete from sessions where expires_at < now()');
    await this.pool.query(
      'insert into sessions (token_hash, user_id, expires_at) values ($1, $2, $3)',
      [tokenHash, userId, expiresAt],
    );
  }

  async findSessionUser(tokenHash: string): Promise<User | null> {
    const { rows } = await this.pool.query<User>(
      `select users.id, users.name, users.email from sessions
       join users on users.id = sessions.user_id
       where token_hash = $1 and expires_at > now()`,
      [tokenHash],
    );
    return rows[0] ?? null;
  }
}
