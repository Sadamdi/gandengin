import { createApp } from './app';
import { loadEnv } from './config/env';
import { createPool } from './db/pool';
import { AiClient } from './lib/ai';
import { createLogger } from './lib/logger';
import { publishAddress } from './lib/publishAddress';
import { loadPersona } from './modules/agent/persona';
import { RunRepository } from './modules/runs/runs.repository';

const env = loadEnv();
const logger = createLogger(env);
const pool = env.DATABASE_URL ? createPool(env.DATABASE_URL) : undefined;
const agent = env.AI_PERSONA_FILE
  ? { ai: new AiClient(env), persona: loadPersona(env.AI_PERSONA_FILE) }
  : undefined;
if (!pool || !agent) {
  logger.warn('Agent asli mati. Isi DATABASE_URL, AI_*, dan AI_PERSONA_FILE untuk menyalakannya.');
}
if (pool && agent) {
  new RunRepository(pool, env.RUNS_PER_DAY).failInterrupted().catch((err: unknown) => {
    logger.error({ err }, 'Tugas lama tidak bisa ditutup');
  });
}

const server = createApp(env, { logger, pool, agent }).listen(env.PORT, env.HOST);
const stopPublishing =
  env.TUNNEL_STATUS_URL && pool ? publishAddress(env.TUNNEL_STATUS_URL, pool, logger) : undefined;

for (const signal of ['SIGINT', 'SIGTERM'] as const) {
  process.on(signal, () => {
    stopPublishing?.();
    server.close(() => void Promise.resolve(pool?.end()).then(() => process.exit(0)));
  });
}
