import { Router } from 'express';
import { claimCheckRequestSchema } from '../../contract/schemas';
import { sendData } from '../../lib/apiResponse';
import { parse } from '../../lib/parse';
import { currentUser } from '../../middleware/currentUser';
import type { ScriptService } from '../scripts/scripts.service';

export function claimRoutes(service: ScriptService): Router {
  const router = Router();
  router.post('/check', async (req, res) => {
    const input = parse(claimCheckRequestSchema, req.body);
    sendData(res, { findings: await service.checkText(currentUser(res).id, input) });
  });
  return router;
}
