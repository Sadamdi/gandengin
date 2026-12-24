import { Router, type RequestHandler } from 'express';
import {
  approvalQuerySchema,
  decisionRequestSchema,
  loginRequestSchema,
  proposalUpdateSchema,
  runRequestSchema,
  scriptUpdateSchema,
} from '../contract/schemas';
import { sendData } from '../lib/apiResponse';
import { AppError } from '../lib/errors';
import { parse } from '../lib/parse';
import type { MockStore } from './mock.store';

const user = { id: 'usr_demo', name: 'Pengguna Demo', email: 'demo@example.com' };
const TOKEN = 'token-tiruan';

const requireToken: RequestHandler = (req, _res, next) => {
  if (req.headers.authorization !== `Bearer ${TOKEN}`) {
    throw new AppError('UNAUTHORIZED', 'Silakan masuk dulu.');
  }
  next();
};

export function mockRoutes(store: MockStore): Router {
  const r = Router();

  r.post('/auth/login', (req, res) => {
    const { email, password } = parse(loginRequestSchema, req.body);
    if (email !== user.email || password !== 'demo') {
      throw new AppError('UNAUTHORIZED', 'Email atau kata sandi salah.');
    }
    sendData(res, { token: TOKEN, user });
  });

  r.use(requireToken);
  r.get('/me', (_req, res) => sendData(res, user));

  r.post('/runs', (req, res) => sendData(res, store.startRun(parse(runRequestSchema, req.body)), 202));
  r.get('/runs', (_req, res) => sendData(res, { items: store.listRuns() }));
  r.get('/runs/:id', (req, res) => sendData(res, store.getRun(req.params.id)));

  r.get('/proposals', (_req, res) => sendData(res, { items: store.listProposals() }));
  r.get('/proposals/:id', (req, res) => sendData(res, store.getProposal(req.params.id)));
  r.patch('/proposals/:id', (req, res) =>
    sendData(res, store.updateProposal(req.params.id, parse(proposalUpdateSchema, req.body))),
  );
  r.post('/proposals/:id/submit', (req, res) =>
    sendData(res, store.submitProposal(req.params.id), 201),
  );

  r.get('/approvals', (req, res) =>
    sendData(res, { items: store.listApprovals(parse(approvalQuerySchema, req.query).status) }),
  );
  r.get('/approvals/:id', (req, res) => sendData(res, store.getApproval(req.params.id)));
  r.post('/approvals/:id/decision', (req, res) =>
    sendData(res, store.decide(req.params.id, parse(decisionRequestSchema, req.body))),
  );

  r.get('/scripts', (_req, res) => sendData(res, { items: store.listScripts() }));
  r.get('/scripts/:id', (req, res) => sendData(res, store.getScript(req.params.id)));
  r.patch('/scripts/:id', (req, res) =>
    sendData(res, store.updateScript(req.params.id, parse(scriptUpdateSchema, req.body))),
  );
  r.post('/scripts/:id/check', (req, res) => sendData(res, store.checkScript(req.params.id)));

  r.get('/connections', (_req, res) => sendData(res, { items: [store.connection] }));
  r.post('/connections/gmail/authorize', (_req, res) =>
    sendData(res, { authorizeUrl: 'https://example.com/izin-gmail-tiruan' }),
  );
  r.delete('/connections/gmail', (_req, res) => sendData(res, store.disconnect()));

  return r;
}
