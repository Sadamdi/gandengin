import { Router, type RequestHandler } from 'express';
import { loginRequestSchema } from '../../contract/schemas';
import { sendData } from '../../lib/apiResponse';
import { parse } from '../../lib/parse';
import { currentUser } from '../../middleware/currentUser';
import type { AuthService } from './auth.service';

/** Menolak permintaan tanpa sesi. Pengguna yang masuk ada di `res.locals.user`. */
export function requireAuth(service: AuthService): RequestHandler {
  return async (req, res, next) => {
    res.locals.user = await service.authenticate(req.headers.authorization);
    next();
  };
}

export function authRoutes(service: AuthService): Router {
  const router = Router();
  router.post('/auth/login', async (req, res) => {
    const { email, password } = parse(loginRequestSchema, req.body);
    sendData(res, await service.login(email, password, req.ip ?? ''));
  });
  router.get('/me', requireAuth(service), (_req, res) => {
    sendData(res, currentUser(res));
  });
  return router;
}
