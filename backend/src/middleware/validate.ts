import type { RequestHandler } from 'express';
import type { ZodType } from 'zod';
import { parse } from '../lib/parse';

/** Replaces req.body with the parsed value, so handlers never see unvalidated fields. */
export function validateBody(schema: ZodType): RequestHandler {
  return (req, _res, next) => {
    req.body = parse(schema, req.body);
    next();
  };
}
