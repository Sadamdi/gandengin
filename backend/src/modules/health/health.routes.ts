import { Router } from 'express';
import { sendData } from '../../lib/apiResponse';

export const healthRoutes = Router();

healthRoutes.get('/', (_req, res) => {
  sendData(res, { status: 'ok', service: 'gandengin-backend' });
});
