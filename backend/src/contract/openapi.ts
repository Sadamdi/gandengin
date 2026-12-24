import { z, type ZodType } from 'zod';
import { errorStatus } from '../lib/errors';
import { endpoints, type Endpoint } from './endpoints';

function schemaOf(schema: ZodType, io: 'input' | 'output') {
  const { $schema: _, ...rest } = z.toJSONSchema(schema, { io });
  return rest;
}

const json = (schema: unknown) => ({ 'application/json': { schema } });

const errorSchema = {
  type: 'object',
  required: ['success', 'error'],
  properties: {
    success: { const: false },
    error: {
      type: 'object',
      required: ['code', 'message'],
      properties: {
        code: { enum: Object.keys(errorStatus) },
        message: { type: 'string' },
        details: {},
      },
    },
  },
};

function operation(e: Endpoint) {
  const pathParams = [...e.path.matchAll(/\{(\w+)\}/g)].map(([, name]) => ({
    name,
    in: 'path',
    required: true,
    schema: { type: 'string' },
  }));
  const queryParams = Object.entries(e.query?.shape ?? {}).map(([name, schema]) => ({
    name,
    in: 'query',
    required: false,
    schema: schemaOf(schema as ZodType, 'input'),
  }));
  const responses: Record<string, unknown> = {
    [e.status]: {
      description: 'Berhasil',
      content: json({
        type: 'object',
        required: ['success', 'data'],
        properties: { success: { const: true }, data: schemaOf(e.data, 'output') },
      }),
    },
  };
  for (const code of e.errors) {
    responses[errorStatus[code]] = {
      description: code,
      content: json({ $ref: '#/components/schemas/Error' }),
    };
  }
  return {
    summary: e.summary,
    tags: [e.path.split('/')[1]],
    security: e.auth ? [{ bearer: [] }] : [],
    parameters: [...pathParams, ...queryParams],
    ...(e.body ? { requestBody: { required: true, content: json(schemaOf(e.body, 'input')) } } : {}),
    responses,
  };
}

export function buildOpenApi() {
  const paths: Record<string, Record<string, unknown>> = {};
  for (const e of endpoints) {
    paths[e.path] = { ...paths[e.path], [e.method]: operation(e) };
  }
  return {
    openapi: '3.1.0',
    info: { title: 'Gandengin API', version: '0.1.0' },
    servers: [{ url: 'http://localhost:4000/api/v1' }],
    paths,
    components: {
      securitySchemes: { bearer: { type: 'http', scheme: 'bearer' } },
      schemas: { Error: errorSchema },
    },
  };
}
