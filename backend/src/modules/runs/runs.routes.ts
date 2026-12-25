import { Router } from 'express';
import { runRequestSchema } from '../../contract/schemas';
import { sendData } from '../../lib/apiResponse';
import { parse } from '../../lib/parse';
import { currentUser } from '../../middleware/currentUser';
import type { RunRepository } from './runs.repository';
import type { RunService } from './runs.service';

export function runRoutes(runs: RunRepository, service: RunService): Router {
  const router = Router();
  router.post('/', async (req, res) => {
    sendData(res, await service.start(currentUser(res), parse(runRequestSchema, req.body)), 202);
  });
  router.get('/', async (_req, res) => {
    sendData(res, { items: await runs.list(currentUser(res).id) });
  });
  router.get('/:id', async (req, res) => {
    sendData(res, await runs.get(currentUser(res).id, req.params.id));
  });
  return router;
}
