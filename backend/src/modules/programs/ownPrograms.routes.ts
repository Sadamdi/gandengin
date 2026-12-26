import { Router } from 'express';
import { ownProgramRequestSchema } from '../../contract/schemas';
import { sendData } from '../../lib/apiResponse';
import { parse } from '../../lib/parse';
import { currentUser } from '../../middleware/currentUser';
import type { OwnProgramRepository } from './ownPrograms.repository';

export function ownProgramRoutes(programs: OwnProgramRepository): Router {
  const router = Router();
  router.get('/', async (_req, res) => {
    sendData(res, { items: await programs.list(currentUser(res).id) });
  });
  router.post('/', async (req, res) => {
    const input = parse(ownProgramRequestSchema, req.body);
    sendData(res, await programs.create(currentUser(res).id, input), 201);
  });
  router.get('/:id', async (req, res) => {
    sendData(res, await programs.get(currentUser(res).id, req.params.id));
  });
  router.patch('/:id', async (req, res) => {
    const input = parse(ownProgramRequestSchema, req.body);
    sendData(res, await programs.update(currentUser(res).id, req.params.id, input));
  });
  router.delete('/:id', async (req, res) => {
    await programs.hide(currentUser(res).id, req.params.id);
    sendData(res, {});
  });
  return router;
}
