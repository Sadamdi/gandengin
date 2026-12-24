import { writeFileSync } from 'node:fs';
import { buildOpenApi } from '../src/contract/openapi';

const target = new URL('../../docs/openapi.json', import.meta.url);
writeFileSync(target, `${JSON.stringify(buildOpenApi(), null, 2)}\n`);
