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
    STORAGE_ENDPOINT: z.url().optional(),
    STORAGE_REGION: z.string().default('us-east-1'),
    STORAGE_BUCKET: z.string().optional(),
    STORAGE_ACCESS_KEY: z.string().optional(),
    STORAGE_SECRET_KEY: z.string().optional(),
  })
  .refine((env) => !(env.MOCK_API && env.NODE_ENV === 'production'), { path: ['MOCK_API'] });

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
