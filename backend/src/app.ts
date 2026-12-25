import cors from 'cors';
import express from 'express';
import type { Pool } from 'pg';
import helmet from 'helmet';
import { pino } from 'pino';
import { pinoHttp } from 'pino-http';
import type { Env } from './config/env';
import { errorHandler, notFound } from './middleware/errorHandler';
import { MockAuthRepository } from './mock/mock.auth';
import { mockRoutes } from './mock/mock.routes';
import { MockStore } from './mock/mock.store';
import { PostgresAuthRepository } from './modules/auth/auth.repository';
import { authRoutes, requireAuth } from './modules/auth/auth.routes';
import { AuthService } from './modules/auth/auth.service';
import { healthRoutes } from './modules/health/health.routes';
import { SampleProgramRepository } from './modules/programs/programs.repository';
import { programRoutes } from './modules/programs/programs.routes';
import { samplePrograms } from './modules/programs/programs.sample';
import { ProgramService } from './modules/programs/programs.service';

export function createApp(env: Env, pool?: Pool) {
  const app = express();
  const logger = pino({
    level: env.LOG_LEVEL,
    // OAuth tokens and cookies travel in these headers.
    redact: ['req.headers.authorization', 'req.headers.cookie', 'res.headers["set-cookie"]'],
  });

  app.disable('x-powered-by');
  app.set('trust proxy', env.TRUST_PROXY_HOPS);
  app.use(pinoHttp({ logger }));
  app.use(helmet());
  app.use(cors({ origin: env.CORS_ORIGINS }));
  app.use(express.json({ limit: '1mb' }));

  const programs = new ProgramService(new SampleProgramRepository(samplePrograms));

  app.use('/api/v1/health', healthRoutes);
  app.use('/api/v1/programs', programRoutes(programs));

  const accounts = pool
    ? new PostgresAuthRepository(pool)
    : env.MOCK_API
      ? new MockAuthRepository()
      : null;
  if (accounts) {
    const auth = new AuthService(accounts);
    app.use('/api/v1', authRoutes(auth));

    // Dipasang paling akhir, jadi modul asli di atas otomatis menggantikan tiruannya.
    if (env.MOCK_API) {
      app.use('/api/v1', requireAuth(auth), mockRoutes(new MockStore(samplePrograms)));
    }
  }

  app.use(notFound);
  app.use(errorHandler);
  return app;
}
