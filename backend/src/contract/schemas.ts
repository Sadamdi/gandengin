import { z } from 'zod';

const id = z.string().min(1).max(80);
const time = z.iso.datetime();
const version = z.number().int().min(1);

export const healthSchema = z.object({ status: z.literal('ok'), service: z.string() });
export const readinessSchema = z.object({
  status: z.enum(['ok', 'not_ready']),
  service: z.string(),
  checks: z.object({ database: z.enum(['ok', 'not_ready']) }),
});

// Akun

export const loginRequestSchema = z.object({
  email: z.email().max(200),
  password: z.string().min(1).max(200),
});
const personName = z.string().trim().min(2).max(60);
export const registerRequestSchema = z.object({
  name: personName,
  email: z.email().max(200),
  password: z.string().min(8).max(200),
});
export const guestRequestSchema = z.object({ name: personName.optional() });
export const userSchema = z.object({
  id,
  name: z.string(),
  email: z.email(),
  /** Terisi untuk akun coba: waktu akun dan semua datanya dihapus. */
  expiresAt: time.nullable(),
});
export const sessionSchema = z.object({ token: z.string().min(1), user: userSchema });
export type User = z.infer<typeof userSchema>;

// Program afiliasi

export const programSchema = z.object({
  id,
  source: z.enum(['registry', 'sample']),
  /** Wajib ditampilkan sebagai label "Contoh" di aplikasi. */
  isSample: z.boolean(),
  name: z.string(),
  category: z.string(),
  summary: z.string(),
  commission: z.object({
    type: z.enum(['recurring', 'one-time', 'tiered', 'hybrid']),
    /** Teks siap tampil, misalnya "20%". Nilai yang tidak diketahui tidak boleh ditebak. */
    label: z.string(),
    percent: z.number().min(0).max(100).nullable(),
  }),
  cookieDays: z.number().int().min(0).nullable(),
  verified: z.boolean(),
  restrictions: z.array(z.string()),
  signupUrl: z.url().nullable(),
});
export const programQuerySchema = z.object({
  q: z.string().trim().max(80).optional(),
  category: z.string().trim().max(80).optional(),
});

// Pekerjaan agent

export const runRequestSchema = z.discriminatedUnion('kind', [
  z.object({
    kind: z.literal('find_programs'),
    niche: z.string().trim().min(2).max(80),
    notes: z.string().trim().max(500).optional(),
  }),
  z.object({
    kind: z.literal('draft_proposal'),
    programId: id,
    creatorProfile: z.string().trim().min(10).max(1000),
  }),
  z.object({
    kind: z.literal('draft_script'),
    programId: id,
    durationSeconds: z.number().int().min(15).max(90),
  }),
]);
export const runStepSchema = z.object({
  id,
  title: z.string(),
  tool: z.string().nullable(),
  status: z.enum(['pending', 'running', 'succeeded', 'failed']),
  summary: z.string().nullable(),
});
export const runResultSchema = z.discriminatedUnion('kind', [
  z.object({
    kind: z.literal('find_programs'),
    recommendations: z.array(z.object({ program: programSchema, reason: z.string() })),
  }),
  z.object({ kind: z.literal('draft_proposal'), proposalId: id }),
  z.object({ kind: z.literal('draft_script'), scriptId: id }),
]);
export const runSchema = z.object({
  id,
  /** Ringkasan tugas yang siap tampil, misalnya "Mencari alat masak kos". */
  title: z.string(),
  kind: z.enum(['find_programs', 'draft_proposal', 'draft_script']),
  status: z.enum(['running', 'succeeded', 'failed']),
  steps: z.array(runStepSchema),
  result: runResultSchema.nullable(),
  errorMessage: z.string().nullable(),
  createdAt: time,
  finishedAt: time.nullable(),
});

// Proposal

export const proposalSchema = z.object({
  id,
  programId: id,
  programName: z.string(),
  recipientEmail: z.email().nullable(),
  subject: z.string(),
  body: z.string(),
  status: z.enum(['draft', 'awaiting_approval', 'sent', 'rejected', 'failed']),
  version,
  updatedAt: time,
});
export const proposalUpdateSchema = z.object({
  version,
  recipientEmail: z.email().max(200).optional(),
  subject: z.string().trim().min(1).max(200).optional(),
  body: z.string().trim().min(1).max(10_000).optional(),
});

// Persetujuan

export const approvalSchema = z.object({
  id,
  action: z.literal('send_email'),
  proposalId: id,
  status: z.enum(['pending', 'approved', 'rejected', 'superseded']),
  /** Sidik jari isi preview. Dikirim balik saat memutuskan. */
  contentHash: z.string().regex(/^[0-9a-f]{64}$/),
  preview: z.object({
    from: z.string(),
    to: z.email(),
    subject: z.string(),
    body: z.string(),
  }),
  impact: z.string(),
  execution: z.object({
    status: z.enum(['not_started', 'running', 'succeeded', 'failed']),
    mode: z.enum(['demo', 'live']),
    message: z.string().nullable(),
  }),
  createdAt: time,
  decidedAt: time.nullable(),
});
export const approvalQuerySchema = z.object({ status: approvalSchema.shape.status.optional() });
export const decisionRequestSchema = z.object({
  decision: z.enum(['approve', 'reject']),
  contentHash: approvalSchema.shape.contentHash,
  reason: z.string().trim().max(500).optional(),
});

// Naskah

export const sceneSchema = z.object({
  id,
  role: z.enum(['hook', 'reveal', 'proof', 'cta']),
  visual: z.string().max(500),
  narration: z.string().max(1000),
});
export const findingSchema = z.object({
  id,
  sceneId: id,
  quote: z.string(),
  risk: z.enum(['low', 'medium', 'high']),
  reason: z.string(),
  suggestion: z.string(),
  rule: z.object({ title: z.string(), url: z.url().nullable() }),
});
export const scriptSchema = z.object({
  id,
  programId: id,
  programName: z.string(),
  durationSeconds: z.number().int(),
  scenes: z.array(sceneSchema),
  findings: z.array(findingSchema),
  /** Null berarti naskah berubah sejak pemeriksaan terakhir. */
  checkedAt: time.nullable(),
  version,
  updatedAt: time,
});
export const scriptUpdateSchema = z.object({
  version,
  scenes: z.array(sceneSchema).min(1).max(12),
});

// Akun terhubung

export const connectionSchema = z.object({
  provider: z.literal('email'),
  status: z.enum(['connected', 'disconnected']),
  mode: z.enum(['demo', 'live']),
  accountEmail: z.email().nullable(),
  scopes: z.array(z.string()),
});
export const authorizeSchema = z.object({ authorizeUrl: z.url() });

// Render video
export const videoStatusSchema = z.enum(['queued', 'running', 'succeeded', 'cancelled', 'failed']);
export const videoSchema = z.object({
  id,
  scriptId: id,
  status: videoStatusSchema,
  progress: z.number().int().min(0).max(100),
  signedUrl: z.url().nullable(),
  errorMessage: z.string().nullable(),
  createdAt: time,
  finishedAt: time.nullable(),
});
export const videoRenderRequestSchema = z.object({ scriptId: id });
export const videoUrlSchema = z.object({ url: z.url(), expiresAt: time });

export type RegisterRequest = z.infer<typeof registerRequestSchema>;
export type Program = z.infer<typeof programSchema>;
export type ProgramQuery = z.infer<typeof programQuerySchema>;
export type RunRequest = z.infer<typeof runRequestSchema>;
export type Run = z.infer<typeof runSchema>;
export type RunResult = z.infer<typeof runResultSchema>;
export type Proposal = z.infer<typeof proposalSchema>;
export type ProposalUpdate = z.infer<typeof proposalUpdateSchema>;
export type Approval = z.infer<typeof approvalSchema>;
export type ApprovalQuery = z.infer<typeof approvalQuerySchema>;
export type DecisionRequest = z.infer<typeof decisionRequestSchema>;
export type Script = z.infer<typeof scriptSchema>;
export type ScriptUpdate = z.infer<typeof scriptUpdateSchema>;
export type Connection = z.infer<typeof connectionSchema>;
export type Video = z.infer<typeof videoSchema>;
export type VideoRenderRequest = z.infer<typeof videoRenderRequestSchema>;
