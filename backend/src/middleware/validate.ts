import type { RequestHandler } from 'express';
import type { ZodType } from 'zod';
import { AppError } from '../lib/errors';

/** Replaces req.body with the parsed value, so handlers never see unvalidated fields. */
export function validateBody(schema: ZodType): RequestHandler {
  return (req, _res, next) => {
    const parsed = schema.safeParse(req.body);
    if (!parsed.success) {
      const details = parsed.error.issues.map(({ path, message }) => ({
        path: path.join('.'),
        message,
      }));
      next(new AppError('VALIDATION', 'Data yang dikirim tidak sesuai.', details));
      return;
    }
    req.body = parsed.data;
    next();
  };
}
