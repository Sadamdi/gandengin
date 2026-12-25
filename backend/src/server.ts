import { pino } from 'pino';
import { createApp } from './app';
import { loadEnv } from './config/env';
import { createPool } from './db/pool';
import { publishAddress } from './lib/publishAddress';

const env = loadEnv();
const pool = env.DATABASE_URL ? createPool(env.DATABASE_URL) : undefined;
const server = createApp(env, pool).listen(env.PORT, env.HOST);
const stopPublishing =
  env.TUNNEL_STATUS_URL && pool
    ? publishAddress(env.TUNNEL_STATUS_URL, pool, pino({ level: env.LOG_LEVEL }))
    : undefined;

for (const signal of ['SIGINT', 'SIGTERM'] as const) {
  process.on(signal, () => {
    stopPublishing?.();
    server.close(() => void Promise.resolve(pool?.end()).then(() => process.exit(0)));
  });
}
