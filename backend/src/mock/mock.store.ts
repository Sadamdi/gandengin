import { createHash, randomUUID } from 'node:crypto';
import type {
  Approval,
  ClaimCheckRequest,
  Commission,
  CommissionRequest,
  Connection,
  DecisionRequest,
  OwnProgramRequest,
  Program,
  Proposal,
  ProposalUpdate,
  Run,
  RunRequest,
  RunResult,
  ScheduleRequest,
  Script,
  ScriptUpdate,
} from '../contract/schemas';
import { AppError } from '../lib/errors';
import { ownProgram } from '../modules/programs/ownPrograms.repository';
import { runTitle } from '../modules/runs/runTitle';

const STEP_MS = 1500;

const now = () => new Date().toISOString();
const newId = (prefix: string) => `${prefix}_${randomUUID()}`;
const hash = (value: unknown) => createHash('sha256').update(JSON.stringify(value)).digest('hex');

const steps: Record<RunRequest['kind'], [title: string, tool: string | null][]> = {
  find_programs: [
    ['Memahami niche', null],
    ['Mencari program', 'search_programs'],
    ['Membandingkan komisi dan syarat', 'get_program'],
  ],
  draft_proposal: [
    ['Membaca detail program', 'get_program'],
    ['Menyusun proposal', null],
  ],
  draft_script: [
    ['Membaca syarat program', 'get_program'],
    ['Menyusun naskah', null],
    ['Memeriksa klaim berisiko', 'check_claims'],
  ],
};

interface PendingRun {
  run: Run;
  startedAt: number;
  finish: () => RunResult;
}

/**
 * Data tiruan di memori supaya aplikasi bisa dikerjakan sebelum backend jadi.
 * Tidak memakai AI dan tidak mengirim apa pun. Hilang saat server dimatikan.
 */
export class MockStore {
  private readonly runs = new Map<string, PendingRun>();
  private readonly proposals = new Map<string, Proposal>();
  private readonly approvals = new Map<string, Approval>();
  private readonly scripts = new Map<string, Script>();
  private readonly ownPrograms = new Map<string, Program>();
  private readonly commissions = new Map<string, Commission>();
  connection: Connection = disconnected();

  constructor(
    private readonly programs: Program[],
    private readonly clock: () => number = Date.now,
  ) {}

  startRun(input: RunRequest): Run {
    const finish = this.plan(input);
    const program =
      input.kind === 'find_programs' ? undefined : this.findProgram(input.programId);
    const run: Run = {
      id: newId('run'),
      title: runTitle(input, program?.name),
      kind: input.kind,
      status: 'running',
      steps: steps[input.kind].map(([title, tool], index) => ({
        id: `step_${index + 1}`,
        title,
        tool,
        status: 'pending',
        summary: null,
      })),
      result: null,
      errorMessage: null,
      createdAt: now(),
      finishedAt: null,
    };
    this.runs.set(run.id, { run, startedAt: this.clock(), finish });
    return this.getRun(run.id);
  }

  listRuns(): Run[] {
    return [...this.runs.keys()].map((id) => this.getRun(id)).reverse();
  }

  /** Langkah maju menurut waktu, jadi aplikasi cukup memanggil ulang alamat ini. */
  getRun(id: string): Run {
    const entry = need(this.runs, id, 'Tugas agent');
    const { run } = entry;
    if (run.status !== 'running') return run;
    const done = Math.floor((this.clock() - entry.startedAt) / STEP_MS);
    run.steps = run.steps.map((step, index) => ({
      ...step,
      status: index < done ? 'succeeded' : index === done ? 'running' : 'pending',
      summary: index < done ? 'Selesai (data tiruan)' : null,
    }));
    if (done >= run.steps.length) {
      run.result = entry.finish();
      run.status = 'succeeded';
      run.finishedAt = now();
    }
    return run;
  }

  listProposals = () => [...this.proposals.values()].reverse();
  getProposal = (id: string) => need(this.proposals, id, 'Proposal');

  updateProposal(id: string, { version, ...changes }: ProposalUpdate): Proposal {
    const current = this.getProposal(id);
    if (current.status === 'sent') throw new AppError('CONFLICT', 'Proposal sudah terkirim.');
    sameVersion(current.version, version);
    this.supersede(id);
    const next: Proposal = {
      ...current,
      ...changes,
      status: 'draft',
      version: version + 1,
      updatedAt: now(),
    };
    this.proposals.set(id, next);
    return next;
  }

  submitProposal(id: string): Approval {
    const proposal = this.getProposal(id);
    if (proposal.status === 'sent') throw new AppError('CONFLICT', 'Proposal sudah terkirim.');
    if (proposal.status === 'awaiting_approval') {
      throw new AppError('CONFLICT', 'Proposal masih menunggu persetujuan.');
    }
    if (!proposal.recipientEmail) throw new AppError('VALIDATION', 'Isi email penerima dulu.');
    const preview = {
      from: 'demo@example.com',
      to: proposal.recipientEmail,
      subject: proposal.subject,
      body: proposal.body,
    };
    const approval: Approval = {
      id: newId('apv'),
      action: 'send_email',
      proposalId: id,
      status: 'pending',
      contentHash: hash(preview),
      preview,
      impact: `Email akan dikirim ke ${preview.to} dan tidak bisa ditarik kembali.`,
      execution: { status: 'not_started', mode: 'demo', message: null },
      createdAt: now(),
      decidedAt: null,
    };
    this.approvals.set(approval.id, approval);
    this.proposals.set(id, { ...proposal, status: 'awaiting_approval' });
    return approval;
  }

  listApprovals(status?: Approval['status']): Approval[] {
    const all = [...this.approvals.values()].reverse();
    return status ? all.filter((approval) => approval.status === status) : all;
  }
  getApproval = (id: string) => need(this.approvals, id, 'Persetujuan');

  decide(id: string, { decision, contentHash }: DecisionRequest): Approval {
    const approval = this.getApproval(id);
    if (approval.status !== 'pending') {
      throw new AppError('CONFLICT', 'Persetujuan ini sudah tidak berlaku.');
    }
    if (approval.contentHash !== contentHash) {
      throw new AppError('CONFLICT', 'Isi yang disetujui berbeda dari isi terbaru.');
    }
    const approved = decision === 'approve';
    const next: Approval = {
      ...approval,
      status: approved ? 'approved' : 'rejected',
      decidedAt: now(),
      execution: approved
        ? { status: 'succeeded', mode: 'demo', message: 'Simulasi: tidak ada email yang dikirim.' }
        : approval.execution,
    };
    this.approvals.set(id, next);
    const proposal = this.getProposal(approval.proposalId);
    this.proposals.set(proposal.id, { ...proposal, status: approved ? 'sent' : 'rejected' });
    return next;
  }

  listScripts = () => [...this.scripts.values()].reverse();
  getScript = (id: string) => need(this.scripts, id, 'Naskah');

  updateScript(id: string, { version, scenes }: ScriptUpdate): Script {
    const current = this.getScript(id);
    sameVersion(current.version, version);
    const next: Script = {
      ...current,
      scenes,
      findings: [],
      checkedAt: null,
      caption: null,
      version: version + 1,
      updatedAt: now(),
    };
    this.scripts.set(id, next);
    return next;
  }

  /** Hanya mengenali "gratis ongkir", cukup untuk menguji tampilan hasil pemeriksaan. */
  checkScript(id: string): Script {
    const current = this.getScript(id);
    const findings = current.scenes.flatMap((scene) => exampleFindings(scene.id, scene.narration));
    const next = { ...current, findings, checkedAt: now() };
    this.scripts.set(id, next);
    return next;
  }

  captionScript(id: string): Script {
    const caption = { text: 'Dapur sempit tetap bisa rapi.', hashtags: ['#dapurkecil', '#anakkos', '#racundapur'], findings: [] };
    const next = { ...this.getScript(id), caption };
    this.scripts.set(id, next);
    return next;
  }

  scheduleScript(id: string, { publishAt, published }: ScheduleRequest): Script {
    const current = this.getScript(id);
    const next = { ...current, publishAt, publishedAt: published ? (current.publishedAt ?? now()) : null };
    this.scripts.set(id, next);
    return next;
  }

  checkText({ text }: ClaimCheckRequest) {
    return { findings: exampleFindings('teks', text) };
  }

  listOwnPrograms = () => [...this.ownPrograms.values()].reverse();
  getOwnProgram = (id: string) => need(this.ownPrograms, id, 'Produk');

  saveOwnProgram(input: OwnProgramRequest, id = newId('own')): Program {
    const program = ownProgram(id, input);
    this.ownPrograms.set(id, program);
    return program;
  }

  hideOwnProgram(id: string) {
    this.getOwnProgram(id);
    this.ownPrograms.delete(id);
  }

  listCommissions = () =>
    [...this.commissions.values()].sort((a, b) => b.earnedOn.localeCompare(a.earnedOn));
  getCommission = (id: string) => need(this.commissions, id, 'Catatan komisi');

  saveCommission(input: CommissionRequest, id = newId('kms')): Commission {
    const appeal = this.commissions.get(id)?.appeal ?? null;
    const commission = { ...input, id, appeal, updatedAt: now() };
    this.commissions.set(id, commission);
    return commission;
  }

  appealCommission(id: string): Commission {
    const current = this.getCommission(id);
    if (current.status !== 'held') {
      throw new AppError('CONFLICT', 'Surat banding hanya untuk komisi yang ditahan.');
    }
    const appeal = {
      body: 'Ini surat banding tiruan untuk menguji tampilan.',
      evidence: ['Tangkapan layar video'],
      weakness: null,
      createdAt: now(),
    };
    const next = { ...current, appeal };
    this.commissions.set(id, next);
    return next;
  }

  removeCommission(id: string) {
    this.getCommission(id);
    this.commissions.delete(id);
  }

  disconnect(): Connection {
    this.connection = disconnected();
    return this.connection;
  }

  private findProgram(id: string): Program | undefined {
    return this.programs.find((program) => program.id === id) ?? this.ownPrograms.get(id);
  }

  private supersede(proposalId: string) {
    for (const approval of this.approvals.values()) {
      if (approval.proposalId === proposalId && approval.status === 'pending') {
        this.approvals.set(approval.id, { ...approval, status: 'superseded', decidedAt: now() });
      }
    }
  }

  private plan(input: RunRequest): () => RunResult {
    if (input.kind === 'find_programs') {
      const recommendations = this.programs.slice(0, 2).map((program) => ({
        program,
        reason: `Contoh alasan: komisi ${program.commission.label} dan syaratnya jelas.`,
      }));
      return () => ({ kind: 'find_programs', recommendations });
    }

    const program = this.findProgram(input.programId);
    if (!program) throw new AppError('NOT_FOUND', 'Program tidak ditemukan.');
    const base = { programId: program.id, programName: program.name, version: 1 };

    if (input.kind === 'draft_proposal') {
      return () => {
        const proposal: Proposal = {
          ...base,
          id: newId('prp'),
          recipientEmail: null,
          subject: `Tawaran kerja sama dengan ${program.name}`,
          body: `Halo tim ${program.name},\n\nIni isi proposal tiruan untuk menguji tampilan.\n\n${input.creatorProfile}`,
          status: 'draft',
          updatedAt: now(),
        };
        this.proposals.set(proposal.id, proposal);
        return { kind: 'draft_proposal', proposalId: proposal.id };
      };
    }

    return () => {
      const script: Script = {
        ...base,
        id: newId('scr'),
        programCategory: program.category,
        durationSeconds: input.durationSeconds,
        scenes: [
          { id: 'scn_1', role: 'hook', visual: 'Dapur sempit yang berantakan', narration: 'Dapur kecil sering bikin repot?' },
          { id: 'scn_2', role: 'reveal', visual: 'Produk dari dekat', narration: `Kenalkan ${program.name}.` },
          { id: 'scn_3', role: 'proof', visual: 'Produk sedang dipakai', narration: 'Aku tunjukkan cara pakainya.' },
          { id: 'scn_4', role: 'cta', visual: 'Tautan di layar', narration: 'Cek tautannya sekarang, gratis ongkir!' },
        ],
        findings: [],
        checkedAt: null,
        caption: null,
        publishAt: null,
        publishedAt: null,
        updatedAt: now(),
      };
      this.scripts.set(script.id, script);
      this.checkScript(script.id);
      return { kind: 'draft_script', scriptId: script.id };
    };
  }
}

function exampleFindings(sceneId: string, text: string): Script['findings'] {
  const quote = /gratis ongkir/i.exec(text)?.[0];
  if (!quote) return [];
  return [
    {
      id: `fnd_${sceneId}`,
      sceneId,
      quote,
      risk: 'high',
      reason: 'Contoh temuan: janji ini dilarang di syarat program tiruan.',
      suggestion: 'Hapus janji tersebut.',
      rule: { title: 'Syarat program tiruan', url: null },
    },
  ];
}

function disconnected(): Connection {
  return { provider: 'email', status: 'disconnected', mode: 'demo', accountEmail: null, scopes: [] };
}

function need<T>(items: Map<string, T>, id: string, label: string): T {
  const item = items.get(id);
  if (!item) throw new AppError('NOT_FOUND', `${label} tidak ditemukan.`);
  return item;
}

function sameVersion(current: number, sent: number) {
  if (current !== sent) {
    throw new AppError('CONFLICT', 'Data sudah berubah. Muat ulang lalu coba lagi.');
  }
}
