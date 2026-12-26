import { Router } from 'express';
import { appealRequestSchema, commissionRequestSchema } from '../../contract/schemas';
import { sendData } from '../../lib/apiResponse';
import { parse } from '../../lib/parse';
import { currentUser } from '../../middleware/currentUser';
import type { CommissionRepository } from './commissions.repository';
import type { CommissionService } from './commissions.service';

export function commissionRoutes(commissions: CommissionRepository, service: CommissionService): Router {
  const router = Router();
  router.get('/', async (_req, res) => {
    sendData(res, { items: await commissions.list(currentUser(res).id) });
  });
  router.post('/', async (req, res) => {
    const input = parse(commissionRequestSchema, req.body);
    sendData(res, await commissions.create(currentUser(res).id, input), 201);
  });
  router.patch('/:id', async (req, res) => {
    const input = parse(commissionRequestSchema, req.body);
    sendData(res, await commissions.update(currentUser(res).id, req.params.id, input));
  });
  router.post('/:id/appeal', async (req, res) => {
    const input = parse(appealRequestSchema, req.body);
    sendData(res, await service.appeal(currentUser(res), req.params.id, input));
  });
  router.delete('/:id', async (req, res) => {
    await commissions.remove(currentUser(res).id, req.params.id);
    sendData(res, {});
  });
  return router;
}
