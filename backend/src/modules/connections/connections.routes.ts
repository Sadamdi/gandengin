import { Router } from 'express';
import { sendData } from '../../lib/apiResponse';
import { currentUser } from '../../middleware/currentUser';
import type { ConnectionRepository } from './connections.repository';

export function connectionRoutes(connections: ConnectionRepository): Router {
  const router = Router();
  router.get('/', async (_req, res) => {
    sendData(res, { items: [await connections.get(currentUser(res).id)] });
  });
  router.post('/email/authorize', async (_req, res) => {
    sendData(res, { authorizeUrl: await connections.authorize(currentUser(res).id) });
  });
  router.delete('/email', async (_req, res) => {
    sendData(res, await connections.disconnect(currentUser(res).id));
  });
  return router;
}

/** Callback ini publik karena Google tidak membawa bearer token aplikasi. */
export function connectionCallbackRoutes(
  connections: ConnectionRepository,
  appRedirectUri: string,
): Router {
  const router = Router();
  router.get('/email/callback', async (req, res) => {
    const redirect = new URL(appRedirectUri);
    redirect.searchParams.set('provider', 'email');
    try {
      const code = typeof req.query.code === 'string' ? req.query.code : '';
      const state = typeof req.query.state === 'string' ? req.query.state : '';
      if (!code || !state) throw new Error('missing oauth callback values');
      res.redirect(await connections.callback(code, state));
    } catch (error) {
      req.log.warn({ err: error }, 'Gmail OAuth callback failed');
      redirect.searchParams.set('status', 'error');
      res.redirect(redirect.toString());
    }
  });
  return router;
}
