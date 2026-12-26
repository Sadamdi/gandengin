import { Router } from 'express';
import {
  appealRequestSchema,
  approvalQuerySchema,
  claimCheckRequestSchema,
  commissionRequestSchema,
  decisionRequestSchema,
  ownProgramRequestSchema,
  proposalUpdateSchema,
  runRequestSchema,
  scheduleRequestSchema,
  scriptUpdateSchema,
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

  r.post('/scripts/:id/caption', (req, res) => sendData(res, store.captionScript(req.params.id)));
  r.patch('/scripts/:id/schedule', (req, res) =>
    sendData(res, store.scheduleScript(req.params.id, parse(scheduleRequestSchema, req.body))),
  );

  r.post('/claims/check', (req, res) =>
    sendData(res, store.checkText(parse(claimCheckRequestSchema, req.body))),
  );

  r.get('/my-programs', (_req, res) => sendData(res, { items: store.listOwnPrograms() }));
  r.post('/my-programs', (req, res) =>
    sendData(res, store.saveOwnProgram(parse(ownProgramRequestSchema, req.body)), 201),
  );
  r.get('/my-programs/:id', (req, res) => sendData(res, store.getOwnProgram(req.params.id)));
  r.patch('/my-programs/:id', (req, res) => {
    const { id } = store.getOwnProgram(req.params.id);
    sendData(res, store.saveOwnProgram(parse(ownProgramRequestSchema, req.body), id));
  });
  r.delete('/my-programs/:id', (req, res) => {
    store.hideOwnProgram(req.params.id);
    sendData(res, {});
  });

  r.get('/commissions', (_req, res) => sendData(res, { items: store.listCommissions() }));
  r.post('/commissions', (req, res) =>
    sendData(res, store.saveCommission(parse(commissionRequestSchema, req.body)), 201),
  );
  r.patch('/commissions/:id', (req, res) => {
    const { id } = store.getCommission(req.params.id);
    sendData(res, store.saveCommission(parse(commissionRequestSchema, req.body), id));
  });
  r.post('/commissions/:id/appeal', (req, res) => {
    const { id } = store.getCommission(req.params.id);
    parse(appealRequestSchema, req.body);
    sendData(res, store.appealCommission(id));
  });
  r.delete('/commissions/:id', (req, res) => {
    store.removeCommission(req.params.id);
    sendData(res, {});
  });

  r.get('/connections', (_req, res) => sendData(res, { items: [store.connection] }));
  r.post('/connections/email/authorize', (_req, res) =>
    sendData(res, { authorizeUrl: 'https://example.com/izin-email-tiruan' }),
  );
  r.delete('/connections/email', (_req, res) => sendData(res, store.disconnect()));

  return r;
}
