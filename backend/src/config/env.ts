import { z } from 'zod';

const envSchema = z
  .object({
    NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
    PORT: z.coerce.number().int().min(1).max(65535).default(4000),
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
