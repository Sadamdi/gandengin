import { Router } from 'express';
import { programController } from './programs.controller';
import type { ProgramService } from './programs.service';

export function programRoutes(service: ProgramService): Router {
  const router = Router();
  const controller = programController(service);
  router.get('/', controller.list);
  router.get('/:id', controller.get);
  return router;
}
