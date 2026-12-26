import { Router } from 'express';
import type { Pool } from 'pg';
import { sendData } from '../../lib/apiResponse';

export function healthRoutes(pool?: Pool): Router {
  const router = Router();
  router.get('/', (_req, res) => {
    sendData(res, { status: 'ok', service: 'gandengin-backend' });
  });
  router.get('/ready', async (_req, res) => {
    if (!pool) {
      sendData(res, {
        status: 'not_ready',
        service: 'gandengin-backend',
        checks: { database: 'not_ready' },
      });
      return;
    }
    try {
      await pool.query('select 1');
      sendData(res, {
        status: 'ok',
        service: 'gandengin-backend',
        checks: { database: 'ok' },
      });
    } catch {
      sendData(res, {
        status: 'not_ready',
        service: 'gandengin-backend',
        checks: { database: 'not_ready' },
      });
    }
  });
  return router;
}
