import { Router } from 'express';
import { videoRenderRequestSchema } from '../../contract/schemas';
import { AppError } from '../../lib/errors';
import { sendData } from '../../lib/apiResponse';
import { parse } from '../../lib/parse';
import { currentUser } from '../../middleware/currentUser';
import type { VideoService } from './videos.service';

export function videoRoutes(service: VideoService): Router {
  const router = Router();
  router.post('/render', async (req, res) => {
    const input = parse(videoRenderRequestSchema, req.body);
    const key = req.get('Idempotency-Key')?.trim();
    if (key && key.length > 120) {
      throw new AppError('VALIDATION', 'Idempotency-Key terlalu panjang.');
    }
    sendData(res, await service.start(currentUser(res).id, input.scriptId, key), 202);
  });
  router.get('/:id', async (req, res) => sendData(res, await service.get(currentUser(res).id, req.params.id)));
  router.post('/:id/cancel', async (req, res) => sendData(res, await service.cancel(currentUser(res).id, req.params.id)));
  router.get('/:id/signed-url', async (req, res) => sendData(res, await service.signedUrl(currentUser(res).id, req.params.id)));
  return router;
}
