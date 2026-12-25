import { Router } from 'express';
import { approvalQuerySchema, decisionRequestSchema } from '../../contract/schemas';
import { sendData } from '../../lib/apiResponse';
import { parse } from '../../lib/parse';
import { currentUser } from '../../middleware/currentUser';
import type { ApprovalRepository } from './approvals.repository';

export function approvalRoutes(approvals: ApprovalRepository): Router {
  const router = Router();
  router.get('/', async (req, res) => {
    const { status } = parse(approvalQuerySchema, req.query);
    sendData(res, { items: await approvals.list(currentUser(res).id, status) });
  });
  router.get('/:id', async (req, res) => {
    sendData(res, await approvals.get(currentUser(res).id, req.params.id));
  });
  router.post('/:id/decision', async (req, res) => {
    const decision = parse(decisionRequestSchema, req.body);
    sendData(res, await approvals.decide(currentUser(res).id, req.params.id, decision));
  });
  return router;
}
