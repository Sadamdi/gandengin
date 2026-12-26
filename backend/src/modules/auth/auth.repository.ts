import type { Pool } from 'pg';
import type { User } from '../../contract/schemas';

export interface Account extends User {
  passwordHash: string;
}

export interface AuthRepository {
  findAccount(email: string): Promise<Account | null>;
  /** Mengembalikan false kalau email sudah dipakai. */
  createAccount(account: Account): Promise<boolean>;
  /** Semua isi ruang kerjanya ikut terhapus. */
  deleteAccount(userId: string): Promise<void>;
  saveSession(tokenHash: string, userId: string, expiresAt: Date): Promise<void>;
  deleteSession(tokenHash: string): Promise<void>;
  findSessionUser(tokenHash: string): Promise<User | null>;
}

type Row<T extends User> = Omit<T, 'expiresAt'> & { expiresAt: Date | null };
const fromRow = <T extends User>(row: Row<T> | undefined) =>
  row ? { ...row, expiresAt: row.expiresAt?.toISOString() ?? null } : null;

export class PostgresAuthRepository implements AuthRepository {
  constructor(private readonly pool: Pool) {}

  async findAccount(email: string): Promise<Account | null> {
    const { rows } = await this.pool.query<Row<Account>>(
      `select id, name, email, expires_at as "expiresAt", password_hash as "passwordHash"
       from users where email = $1 and (expires_at is null or expires_at > now())`,
      [email],
    );
    return fromRow(rows[0]);
  }

  async createAccount({ id, name, email, expiresAt, passwordHash }: Account): Promise<boolean> {
    await this.pool.query('delete from users where expires_at < now()');
    const { rowCount } = await this.pool.query(
      `insert into users (id, name, email, expires_at, password_hash) values ($1, $2, $3, $4, $5)
       on conflict (email) do nothing`,
      [id, name, email, expiresAt, passwordHash],
    );
    return rowCount === 1;
  }

  async deleteAccount(userId: string): Promise<void> {
    await this.pool.query('delete from users where id = $1', [userId]);
  }

  async saveSession(tokenHash: string, userId: string, expiresAt: Date): Promise<void> {
    await this.pool.query('delete from sessions where expires_at < now()');
    await this.pool.query(
      'insert into sessions (token_hash, user_id, expires_at) values ($1, $2, $3)',
      [tokenHash, userId, expiresAt],
    );
  }

  async deleteSession(tokenHash: string): Promise<void> {
    await this.pool.query('delete from sessions where token_hash = $1', [tokenHash]);
  }

  async findSessionUser(tokenHash: string): Promise<User | null> {
    const { rows } = await this.pool.query<Row<User>>(
      `select users.id, users.name, users.email, users.expires_at as "expiresAt" from sessions
       join users on users.id = sessions.user_id
       where token_hash = $1 and sessions.expires_at > now()
         and (users.expires_at is null or users.expires_at > now())`,
      [tokenHash],
    );
    return fromRow(rows[0]);
  }
}
