import { Router } from 'express';
import { proposalUpdateSchema } from '../../contract/schemas';
import { sendData } from '../../lib/apiResponse';
import { parse } from '../../lib/parse';
import { currentUser } from '../../middleware/currentUser';
import type { ApprovalRepository } from '../approvals/approvals.repository';
import type { ProposalRepository } from './proposals.repository';

export function proposalRoutes(proposals: ProposalRepository, approvals: ApprovalRepository): Router {
  const router = Router();
  router.get('/', async (_req, res) => {
    sendData(res, { items: await proposals.list(currentUser(res).id) });
  });
  router.get('/:id', async (req, res) => {
    sendData(res, await proposals.get(currentUser(res).id, req.params.id));
  });
  router.patch('/:id', async (req, res) => {
    const update = parse(proposalUpdateSchema, req.body);
    sendData(res, await proposals.update(currentUser(res).id, req.params.id, update));
  });
  router.post('/:id/submit', async (req, res) => {
    sendData(res, await approvals.submit(currentUser(res).id, req.params.id), 201);
  });
  return router;
}
