import { pino } from 'pino';
import type { Env } from '../config/env';

export const createLogger = (env: Env) =>
  pino({
    level: env.LOG_LEVEL,
    // OAuth tokens and cookies travel in these headers.
    redact: ['req.headers.authorization', 'req.headers.cookie', 'res.headers["set-cookie"]'],
  });
