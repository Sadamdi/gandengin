import cors from 'cors';
import express from 'express';
import helmet from 'helmet';
import { pino } from 'pino';
import { pinoHttp } from 'pino-http';
import type { Env } from './config/env';
import { errorHandler, notFound } from './middleware/errorHandler';
import { healthRoutes } from './modules/health/health.routes';

export function createApp(env: Env) {
  const app = express();
  const logger = pino({
    level: env.LOG_LEVEL,
    // OAuth tokens and cookies travel in these headers.
    redact: ['req.headers.authorization', 'req.headers.cookie', 'res.headers["set-cookie"]'],
  });

  app.disable('x-powered-by');
  app.use(pinoHttp({ logger }));
  app.use(helmet());
  app.use(cors({ origin: env.CORS_ORIGINS }));
  app.use(express.json({ limit: '1mb' }));

  app.use('/api/v1/health', healthRoutes);

  app.use(notFound);
  app.use(errorHandler);
  return app;
}
