import { Router } from 'express';
import { scriptUpdateSchema } from '../../contract/schemas';
import { sendData } from '../../lib/apiResponse';
import { parse } from '../../lib/parse';
import { currentUser } from '../../middleware/currentUser';
import type { ScriptRepository } from './scripts.repository';
import type { ScriptService } from './scripts.service';

export function scriptRoutes(scripts: ScriptRepository, service: ScriptService): Router {
  const router = Router();
  router.get('/', async (_req, res) => {
    sendData(res, { items: await scripts.list(currentUser(res).id) });
  });
  router.get('/:id', async (req, res) => {
    sendData(res, await scripts.get(currentUser(res).id, req.params.id));
  });
  router.patch('/:id', async (req, res) => {
    const update = parse(scriptUpdateSchema, req.body);
    sendData(res, await scripts.update(currentUser(res).id, req.params.id, update));
  });
  router.post('/:id/check', async (req, res) => {
    sendData(res, await service.check(currentUser(res).id, req.params.id));
  });
  return router;
}
