import cors from 'cors';
import express, { type Router } from 'express';
import helmet from 'helmet';
import type { Pool } from 'pg';
import type { Logger } from 'pino';
import { pinoHttp } from 'pino-http';
import type { Env } from './config/env';
import type { Ai } from './lib/ai';
import { McpClient } from './lib/mcpClient';
import { errorHandler, notFound } from './middleware/errorHandler';
import { limitByIp } from './middleware/limitByIp';
import { MockAuthRepository } from './mock/mock.auth';
import { mockRoutes } from './mock/mock.routes';
import { MockStore } from './mock/mock.store';
import type { Persona } from './modules/agent/persona';
import { ApprovalRepository } from './modules/approvals/approvals.repository';
import { approvalRoutes } from './modules/approvals/approvals.routes';
import { PostgresAuthRepository } from './modules/auth/auth.repository';
import { authRoutes, requireAuth } from './modules/auth/auth.routes';
import { AuthService } from './modules/auth/auth.service';
import { claimRoutes } from './modules/claims/claims.routes';
import { CommissionRepository } from './modules/commissions/commissions.repository';
import { commissionRoutes } from './modules/commissions/commissions.routes';
import { CommissionService } from './modules/commissions/commissions.service';
import { connectionRoutes } from './modules/connections/connections.routes';
import { healthRoutes } from './modules/health/health.routes';
import { OwnProgramRepository } from './modules/programs/ownPrograms.repository';
import { ownProgramRoutes } from './modules/programs/ownPrograms.routes';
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
  app.use(helmet());
  app.use(cors({ origin: env.CORS_ORIGINS }));
  app.use(express.json({ limit: '1mb' }));

  const programSource = createProgramSource(env, logger);
  const programs = new ProgramService(programSource);
  app.use('/api/v1/health', healthRoutes);
  app.use('/api/v1/programs', limitByIp(120, 1), programRoutes(programs));

  const accounts = pool
    ? new PostgresAuthRepository(pool)
    : env.MOCK_API
      ? new MockAuthRepository()
      : null;
  if (accounts) {
    const auth = new AuthService(accounts);
    app.use('/api/v1', authRoutes(auth));
    // Data asli dan tiruan tidak dicampur, karena hasil agent merujuk ke proposal dan naskah.
    if (pool && agent) {
      app.use('/api/v1', requireAuth(auth), userRoutes(env, { logger, pool, agent }, programSource));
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
): Router {
  const router = express.Router();
  const ownPrograms = new OwnProgramRepository(pool);
  const programs = new ProgramService(programSource, ownPrograms);
  const proposals = new ProposalRepository(pool);
  const approvals = new ApprovalRepository(pool, env.EMAIL_FROM);
  const scripts = new ScriptRepository(pool);
  const scriptService = new ScriptService(scripts, programs, ai, persona);
  const commissions = new CommissionRepository(pool);
  const commissionService = new CommissionService(commissions, scripts, ai, persona.draft_appeal);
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

  // Batas per akun saja bisa dilewati dengan membuat banyak akun coba.
  router.use('/runs', limitByIp(60, 60, ['POST']));
  router.use(
    ['/claims/check', '/scripts/:id/check', '/scripts/:id/caption', '/commissions/:id/appeal'],
    limitByIp(120, 60, ['POST']),
  );
  router.use('/runs', runRoutes(runs, runService));
  router.use('/proposals', proposalRoutes(proposals, approvals));
  router.use('/approvals', approvalRoutes(approvals));
  router.use('/scripts', scriptRoutes(scripts, scriptService));
  router.use('/my-programs', ownProgramRoutes(ownPrograms));
  router.use('/claims', claimRoutes(scriptService));
  router.use('/commissions', commissionRoutes(commissions, commissionService));
  router.use('/connections', connectionRoutes());
  return router;
}
