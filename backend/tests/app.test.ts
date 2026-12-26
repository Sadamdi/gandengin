import express from 'express';
import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { z } from 'zod';
import { createTestApp } from './helpers';
import { loadEnv } from '../src/config/env';
import { errorHandler } from '../src/middleware/errorHandler';
import { validateBody } from '../src/middleware/validate';

const env = loadEnv({ NODE_ENV: 'test', LOG_LEVEL: 'silent', CORS_ORIGINS: 'https://boleh.example' });
const app = createTestApp(env);

describe('kerangka API', () => {
  it('menjawab health', async () => {
    const res = await request(app).get('/api/v1/health');
    expect(res.status).toBe(200);
    expect(res.body).toEqual({ success: true, data: { status: 'ok', service: 'gandengin-backend' } });
  });

  it('memakai format galat yang sama untuk alamat yang tidak ada', async () => {
    const res = await request(app).get('/api/v1/tidak-ada');
    expect(res.status).toBe(404);
    expect(res.body.error.code).toBe('NOT_FOUND');
  });

  it('menolak JSON rusak tanpa membocorkan detail', async () => {
    const res = await request(app).post('/api/v1/health').type('json').send('{rusak');
    expect(res.status).toBe(400);
    expect(res.body.error).toEqual({
      code: 'VALIDATION',
      message: 'Isi permintaan tidak dapat dibaca.',
    });
  });

  it('hanya mengizinkan asal web yang terdaftar', async () => {
    const allowed = await request(app).get('/api/v1/health').set('Origin', 'https://boleh.example');
    const denied = await request(app).get('/api/v1/health').set('Origin', 'https://asing.example');
    expect(allowed.headers['access-control-allow-origin']).toBe('https://boleh.example');
    expect(denied.headers['access-control-allow-origin']).toBeUndefined();
  });
});

describe('validateBody', () => {
  const probe = express();
  probe.use(express.json());
  probe.post('/', validateBody(z.object({ nama: z.string().min(1) })), (req, res) => {
    res.json(req.body);
  });
  probe.use(errorHandler);

  it('membuang field yang tidak dikenal', async () => {
    const res = await request(probe).post('/').send({ nama: 'Contoh', peran: 'admin' });
    expect(res.body).toEqual({ nama: 'Contoh' });
  });

  it('menyebut field yang salah', async () => {
    const res = await request(probe).post('/').send({ nama: '' });
    expect(res.status).toBe(400);
    expect(res.body.error.details[0].path).toBe('nama');
  });
});

describe('loadEnv', () => {
  it('menyebut nama variabel yang salah, bukan nilainya', () => {
    expect(() => loadEnv({ PORT: 'rahasia' })).toThrow('PORT');
    expect(() => loadEnv({ PORT: 'rahasia' })).not.toThrow('rahasia');
  });

  it('menolak production tanpa layanan wajib', () => {
    expect(() => loadEnv({ NODE_ENV: 'production', MOCK_API: 'false' })).toThrow('NODE_ENV');
  });
});
