import { Router, type RequestHandler } from 'express';
import {
  guestRequestSchema,
  loginRequestSchema,
  registerRequestSchema,
} from '../../contract/schemas';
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
  router.post('/auth/register', async (req, res) => {
    const input = parse(registerRequestSchema, req.body);
    sendData(res, await service.register(input, req.ip ?? ''), 201);
  });
  router.post('/auth/guest', async (req, res) => {
    const { name } = parse(guestRequestSchema, req.body ?? {});
    sendData(res, await service.createGuest(name ?? 'Kreator', req.ip ?? ''), 201);
  });
  router.post('/auth/logout', requireAuth(service), async (req, res) => {
    await service.logout(req.headers.authorization);
    sendData(res, {});
  });
  router.get('/me', requireAuth(service), (_req, res) => {
    sendData(res, currentUser(res));
  });
  router.delete('/me', requireAuth(service), async (_req, res) => {
    await service.deleteAccount(currentUser(res));
    sendData(res, {});
  });
  return router;
}
