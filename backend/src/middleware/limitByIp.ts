import type { RequestHandler } from 'express';
import { RateLimit } from '../lib/rateLimit';

const MINUTE_MS = 60 * 1000;

/** Batas per jaringan. Longgar, karena satu kampus atau operator bisa memakai satu alamat bersama. */
export function limitByIp(max: number, minutes: number, methods?: string[]): RequestHandler {
  const limit = new RateLimit(
    max,
    minutes * MINUTE_MS,
    'Terlalu banyak permintaan dari jaringan ini. Coba lagi nanti.',
  );
  return (req, _res, next) => {
    if (!methods || methods.includes(req.method)) {
      const key = req.ip ?? '';
      limit.check(key);
      limit.count(key);
    }
    next();
  };
}
