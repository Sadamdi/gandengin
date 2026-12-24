import type { z, ZodType } from 'zod';
import { AppError } from './errors';

export function parse<T extends ZodType>(schema: T, value: unknown): z.output<T> {
  const parsed = schema.safeParse(value);
  if (parsed.success) return parsed.data;
  const details = parsed.error.issues.map(({ path, message }) => ({
    path: path.join('.'),
    message,
  }));
  throw new AppError('VALIDATION', 'Data yang dikirim tidak sesuai.', details);
}
