import type { Request, Response } from 'express';
import { programQuerySchema } from '../../contract/schemas';
import { sendData } from '../../lib/apiResponse';
import { parse } from '../../lib/parse';
import type { ProgramService } from './programs.service';

export function programController(service: ProgramService) {
  return {
    async list(req: Request, res: Response) {
      sendData(res, { items: await service.search(parse(programQuerySchema, req.query)) });
    },
    async get(req: Request<{ id: string }>, res: Response) {
      sendData(res, await service.get(req.params.id));
    },
  };
}
