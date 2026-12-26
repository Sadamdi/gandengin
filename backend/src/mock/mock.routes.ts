import { Router } from 'express';
import {
  approvalQuerySchema,
  decisionRequestSchema,
  proposalUpdateSchema,
  runRequestSchema,
  scriptUpdateSchema,
  videoRenderRequestSchema,
} from '../contract/schemas';
import { sendData } from '../lib/apiResponse';
import { parse } from '../lib/parse';
import type { MockStore } from './mock.store';

export function mockRoutes(store: MockStore): Router {
  const r = Router();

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
  r.post('/connections/email/authorize', (_req, res) =>
    sendData(res, { authorizeUrl: 'https://example.com/izin-email-tiruan' }),
  );
  r.delete('/connections/email', (_req, res) => sendData(res, store.disconnect()));

  r.post('/videos/render', (req, res) =>
    sendData(res, store.renderVideo(parse(videoRenderRequestSchema, req.body).scriptId), 202),
  );
  r.get('/videos/:id', (req, res) => sendData(res, store.getVideo(req.params.id)));
  r.post('/videos/:id/cancel', (req, res) => sendData(res, store.cancelVideo(req.params.id)));
  r.get('/videos/:id/signed-url', (req, res) => {
    store.getVideo(req.params.id);
    sendData(res, {
      url: `https://example.com/videos/${req.params.id}.mp4`,
      expiresAt: new Date(Date.now() + 900_000).toISOString(),
    });
  });

  return r;
}
