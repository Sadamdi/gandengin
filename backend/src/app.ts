import cors from 'cors';
import express, { type Router } from 'express';
import helmet from 'helmet';
import type { Pool } from 'pg';
import type { Logger } from 'pino';
import { pinoHttp } from 'pino-http';
import type { Env } from './config/env';
import type { Ai } from './lib/ai';
import { McpClient } from './lib/mcpClient';
import { Storage } from './lib/storage';
import { errorHandler, notFound } from './middleware/errorHandler';
import { MockAuthRepository } from './mock/mock.auth';
import { mockRoutes } from './mock/mock.routes';
import { MockStore } from './mock/mock.store';
import type { Persona } from './modules/agent/persona';
import { ApprovalRepository } from './modules/approvals/approvals.repository';
import { approvalRoutes } from './modules/approvals/approvals.routes';
import { PostgresAuthRepository } from './modules/auth/auth.repository';
import { authRoutes, requireAuth } from './modules/auth/auth.routes';
import { AuthService } from './modules/auth/auth.service';
import { connectionCallbackRoutes, connectionRoutes } from './modules/connections/connections.routes';
import { ConnectionRepository } from './modules/connections/connections.repository';
import { healthRoutes } from './modules/health/health.routes';
import {
  CombinedProgramRepository,
  RegistryProgramRepository,
  registryTools,
} from './modules/programs/programs.registry';
import { SampleProgramRepository, type ProgramRepository } from './modules/programs/programs.repository';
import { programRoutes } from './modules/programs/programs.routes';
import { samplePrograms } from './modules/programs/programs.sample';
import { ProgramService } from './modules/programs/programs.service';
import { ProposalRepository } from './modules/proposals/proposals.repository';
import { proposalRoutes } from './modules/proposals/proposals.routes';
import { RunRepository } from './modules/runs/runs.repository';
import { runRoutes } from './modules/runs/runs.routes';
import { RunService } from './modules/runs/runs.service';
import { ScriptRepository } from './modules/scripts/scripts.repository';
import { scriptRoutes } from './modules/scripts/scripts.routes';
import { ScriptService } from './modules/scripts/scripts.service';
import { VideoRepository } from './modules/videos/videos.repository';
import { videoRoutes } from './modules/videos/videos.routes';
import { VideoService } from './modules/videos/videos.service';

export interface Services {
  logger: Logger;
  pool?: Pool;
  /** Tanpa ini, endpoint agent hanya bisa dijawab server tiruan. */
  agent?: { ai: Ai; persona: Persona };
}

export function createApp(env: Env, { logger, pool, agent }: Services) {
  const app = express();

  app.disable('x-powered-by');
  app.set('trust proxy', env.TRUST_PROXY_HOPS);
  app.use(pinoHttp({ logger }));
  app.use((req, res, next) => {
    res.setHeader('x-request-id', String(req.id));
    next();
  });
  app.use(helmet());
  app.use(cors({ origin: env.CORS_ORIGINS }));
  app.use(express.json({ limit: '1mb' }));

  const programSource = createProgramSource(env, logger);
  const programs = new ProgramService(programSource);
  app.use('/api/v1/health', healthRoutes(pool));
  app.use('/api/v1/programs', programRoutes(programs));

  const accounts = pool
    ? new PostgresAuthRepository(pool)
    : env.MOCK_API
      ? new MockAuthRepository()
      : null;
  const connections = pool ? new ConnectionRepository(pool, env) : null;
  if (connections) app.use('/api/v1/connections', connectionCallbackRoutes(connections, env.APP_OAUTH_REDIRECT_URI));
  if (accounts) {
    const auth = new AuthService(accounts);
    app.use('/api/v1', authRoutes(auth));
    // Data asli dan tiruan tidak dicampur, karena hasil agent merujuk ke proposal dan naskah.
    if (pool && agent) {
      app.use('/api/v1', requireAuth(auth), userRoutes(env, { logger, pool, agent }, programSource, programs, connections!));
    } else if (env.MOCK_API) {
      app.use('/api/v1', requireAuth(auth), mockRoutes(new MockStore(samplePrograms)));
    }
  }

  app.use(notFound);
  app.use(errorHandler);
  return app;
}

function createProgramSource(env: Env, logger: Logger): ProgramRepository {
  const samples = new SampleProgramRepository(samplePrograms);
  if (!env.PROGRAM_MCP_URL) return samples;
  const registry = new RegistryProgramRepository(new McpClient(env.PROGRAM_MCP_URL, registryTools));
  return new CombinedProgramRepository(samples, registry, (err) => {
    logger.warn({ err }, 'Registri program tidak bisa dipakai');
  });
}

function userRoutes(
  env: Env,
  { logger, pool, agent: { ai, persona } }: Required<Services>,
  programSource: ProgramRepository,
  programs: ProgramService,
  connections: ConnectionRepository,
): Router {
  const router = express.Router();
  const proposals = new ProposalRepository(pool);
  const approvals = new ApprovalRepository(pool, env.EMAIL_FROM, connections);
  const scripts = new ScriptRepository(pool);
  const scriptService = new ScriptService(scripts, programs, ai, persona.check_claims);
  const videos = new VideoRepository(pool);
  const videoService = new VideoService(videos, scripts, env, createStorage(env), logger);
  videoService.startWorker();
  const runs = new RunRepository(pool, env);
  const runService = new RunService({
    runs,
    programSource,
    programs,
    proposals,
    scripts,
    scriptService,
    ai,
    persona,
    logger,
  });
  runService.startWorker();

  router.use('/runs', runRoutes(runs, runService));
  router.use('/proposals', proposalRoutes(proposals, approvals));
  router.use('/approvals', approvalRoutes(approvals));
  router.use('/scripts', scriptRoutes(scripts, scriptService));
  router.use('/connections', connectionRoutes(connections));
  router.use('/videos', videoRoutes(videoService));
  return router;
}

function createStorage(env: Env): Storage | undefined {
  if (!env.STORAGE_ENDPOINT || !env.STORAGE_BUCKET || !env.STORAGE_ACCESS_KEY || !env.STORAGE_SECRET_KEY) return undefined;
  return new Storage(env);
}
