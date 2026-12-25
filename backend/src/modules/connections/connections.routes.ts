import { Router } from 'express';
import type { Connection } from '../../contract/schemas';
import { sendData } from '../../lib/apiResponse';
import { AppError } from '../../lib/errors';

/** Akun email asli belum bisa dihubungkan. Selama itu semua pengiriman memakai mode demo. */
const demo: Connection = {
  provider: 'email',
  status: 'disconnected',
  mode: 'demo',
  accountEmail: null,
  scopes: [],
};

export function connectionRoutes(): Router {
  const router = Router();
  router.get('/', (_req, res) => sendData(res, { items: [demo] }));
  router.post('/email/authorize', () => {
    throw new AppError('CONFLICT', 'Akun email belum bisa dihubungkan. Pengiriman memakai mode demo.');
  });
  router.delete('/email', (_req, res) => sendData(res, demo));
  return router;
}
