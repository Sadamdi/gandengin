import { createApp } from './app';
import { loadEnv } from './config/env';

const env = loadEnv();
const server = createApp(env).listen(env.PORT);

for (const signal of ['SIGINT', 'SIGTERM'] as const) {
  process.on(signal, () => {
    server.close(() => process.exit(0));
  });
}
