import { z } from 'zod';

const list = z
  .string()
  .default('')
  .transform((value) =>
    value
      .split(',')
      .map((item) => item.trim())
      .filter(Boolean),
  );

const envSchema = z
  .object({
    NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
    PORT: z.coerce.number().int().min(1).max(65535).default(4000),
    /** Isi 127.0.0.1 kalau server hanya boleh dibuka lewat terowongan. */
    HOST: z.string().default('0.0.0.0'),
    CORS_ORIGINS: z
      .string()
      .default('http://localhost:5173')
      .transform((value) =>
        value
          .split(',')
          .map((origin) => origin.trim())
          .filter(Boolean),
      ),
    LOG_LEVEL: z
      .enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent'])
      .default('info'),
    /** Menyajikan data tiruan untuk endpoint yang belum dibuat. */
    MOCK_API: z.stringbool().default(false),
    /** Tanpa ini, login hanya tersedia lewat akun tiruan. */
    DATABASE_URL: z.url().optional(),
    /** Jumlah proxy di depan server, untuk membaca alamat IP pengguna. */
    TRUST_PROXY_HOPS: z.coerce.number().int().min(0).max(5).default(0),
    /** Alamat status terowongan di mesin yang sama. Kosongkan kalau tidak memakainya. */
    TUNNEL_STATUS_URL: z.url().optional(),
    /** Endpoint yang kompatibel dengan format chat completions, tanpa garis miring di akhir. */
    AI_BASE_URL: z.url().optional(),
    AI_API_KEYS: list,
    /** Urutan model: yang pertama utama, sisanya cadangan. */
    AI_MODELS: list,
    /** Berkas instruksi untuk model, di luar repo. Bentuknya ada di persona.example.md. */
    AI_PERSONA_FILE: z.string().optional(),
    /** Batas tugas agent per pengguna dalam 24 jam. */
    RUNS_PER_DAY: z.coerce.number().int().min(1).default(100),
    /** Batas yang sama untuk akun coba. */
    GUEST_RUNS_PER_DAY: z.coerce.number().int().min(1).default(20),
    /** Batas tugas semua pengguna dalam 24 jam, supaya biaya AI tidak lepas kendali. */
    TOTAL_RUNS_PER_DAY: z.coerce.number().int().min(1).default(800),
    /** Alamat server MCP registri program. Kalau kosong, hanya data contoh yang dipakai. */
    PROGRAM_MCP_URL: z.url().optional(),
    /** Nama pengirim yang tampil di pratinjau email. */
    EMAIL_FROM: z.string().default('demo@example.com'),
    /** Kredensial OAuth Gmail. Kalau kosong, aplikasi tetap berada dalam mode demo. */
    GMAIL_CLIENT_ID: z.string().optional(),
    GMAIL_CLIENT_SECRET: z.string().optional(),
    GMAIL_REDIRECT_URI: z.url().optional(),
    /** URL deep link/web yang dibuka setelah callback Gmail selesai. */
    APP_OAUTH_REDIRECT_URI: z.url().default('gandengin://oauth/email'),
    /** Kunci 32 byte dalam base64 untuk mengenkripsi token Gmail di database. */
    OAUTH_ENCRYPTION_KEY: z.string().optional(),
    STORAGE_ENDPOINT: z.url().optional(),
    STORAGE_REGION: z.string().default('us-east-1'),
    STORAGE_BUCKET: z.string().optional(),
    STORAGE_ACCESS_KEY: z.string().optional(),
    STORAGE_SECRET_KEY: z.string().optional(),
    FFMPEG_BIN: z.string().default('ffmpeg'),
    VIDEO_URL_TTL_SECONDS: z.coerce.number().int().min(60).max(86_400).default(900),
  })
  .refine((env) => !(env.MOCK_API && env.NODE_ENV === 'production'), {
    path: ['MOCK_API'],
    message: 'MOCK_API tidak boleh aktif di production.',
  })
  .refine(
    (env) =>
      Boolean(env.GMAIL_CLIENT_ID) === Boolean(env.GMAIL_CLIENT_SECRET) &&
      Boolean(env.GMAIL_CLIENT_ID) === Boolean(env.GMAIL_REDIRECT_URI),
    { path: ['GMAIL_CLIENT_ID'], message: 'Kredensial Gmail harus diisi lengkap atau dikosongkan.' },
  )
  .refine(
    (env) => !env.OAUTH_ENCRYPTION_KEY || Buffer.from(env.OAUTH_ENCRYPTION_KEY, 'base64').length === 32,
    { path: ['OAUTH_ENCRYPTION_KEY'], message: 'OAUTH_ENCRYPTION_KEY harus berisi 32 byte dalam base64.' },
  )
  .refine(
    (env) =>
      env.NODE_ENV !== 'production' ||
      (Boolean(env.DATABASE_URL) &&
        Boolean(env.AI_BASE_URL) &&
        env.AI_API_KEYS.length > 0 &&
        env.AI_MODELS.length > 0 &&
        Boolean(env.AI_PERSONA_FILE) &&
        Boolean(env.GMAIL_CLIENT_ID) &&
        Boolean(env.OAUTH_ENCRYPTION_KEY) &&
        Boolean(env.STORAGE_ENDPOINT) &&
        Boolean(env.STORAGE_BUCKET) &&
        Boolean(env.STORAGE_ACCESS_KEY) &&
        Boolean(env.STORAGE_SECRET_KEY)),
    {
      path: ['NODE_ENV'],
      message: 'Production membutuhkan database, AI, Gmail OAuth, dan storage lengkap.',
    },
  );

export type Env = z.infer<typeof envSchema>;

export function loadEnv(source: NodeJS.ProcessEnv = process.env): Env {
  const parsed = envSchema.safeParse(source);
  if (!parsed.success) {
    const names = parsed.error.issues.map((issue) => issue.path.join('.')).join(', ');
    // Only names are reported, so a bad secret never reaches the log.
    throw new Error(`Invalid environment variables: ${names}`);
  }
  return parsed.data;
}
