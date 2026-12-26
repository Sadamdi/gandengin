import { z } from 'zod';

const id = z.string().min(1).max(80);
const time = z.iso.datetime();
const version = z.number().int().min(1);

export const healthSchema = z.object({ status: z.literal('ok'), service: z.string() });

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
  source: z.enum(['registry', 'sample', 'own']),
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

/** Produk yang ditulis pengguna sendiri, misalnya dari etalase yang sudah ia punya. */
export const ownProgramRequestSchema = z.object({
  name: z.string().trim().min(2).max(120),
  category: z.string().trim().min(2).max(80),
  summary: z.string().trim().max(400).default(''),
  commissionPercent: z.number().min(0).max(100).nullable(),
  /** Aturan dari pemilik produk. Naskah dan caption diperiksa terhadap ini. */
  restrictions: z.array(z.string().trim().min(3).max(300)).max(10).default([]),
  productUrl: z.url({ protocol: /^https?$/ }).max(500).nullable().default(null),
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
  /** Satu baris, supaya tidak bisa menyelipkan kepala email lain. */
  subject: z.string().trim().min(1).max(200).regex(/^[^\r\n]*$/).optional(),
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
export const captionSchema = z.object({
  text: z.string(),
  hashtags: z.array(z.string()),
  findings: z.array(findingSchema),
});
export const scriptSchema = z.object({
  id,
  programId: id,
  programName: z.string(),
  /** Kosong untuk naskah yang dibuat sebelum kolom ini ada. */
  programCategory: z.string(),
  durationSeconds: z.number().int(),
  scenes: z.array(sceneSchema),
  findings: z.array(findingSchema),
  /** Null berarti naskah berubah sejak pemeriksaan terakhir. */
  checkedAt: time.nullable(),
  /** Null kalau belum dibuat, atau naskahnya sudah berubah. */
  caption: captionSchema.nullable(),
  /** Rencana tayang. Aplikasi tidak mengunggah apa pun. */
  publishAt: time.nullable(),
  /** Diisi saat pengguna menandai kontennya sudah tayang. */
  publishedAt: time.nullable(),
  version,
  updatedAt: time,
});
export const scriptUpdateSchema = z.object({
  version,
  scenes: z.array(sceneSchema).min(1).max(12),
});

export const scheduleRequestSchema = z.object({
  publishAt: time.nullable(),
  published: z.boolean().default(false),
});

// Cek kalimat bebas, misalnya caption. Teksnya tidak disimpan.

export const claimCheckRequestSchema = z.object({
  text: z.string().trim().min(3).max(2000),
  /** Diisi supaya syarat program itu ikut diperiksa. */
  programId: id.optional(),
});
export const claimCheckSchema = z.object({ findings: z.array(findingSchema) });

// Catatan komisi

const rupiah = z.number().int().min(0).max(100_000_000_000);
export const commissionSchema = z.object({
  id,
  programName: z.string(),
  /** Komisi sebelum dipotong, dalam rupiah. */
  amount: rupiah,
  /** Potongan yang benar-benar terjadi, ditulis pengguna. Tidak pernah ditebak server. */
  deducted: rupiah,
  status: z.enum(['waiting', 'paid', 'held']),
  earnedOn: z.iso.date(),
  note: z.string(),
  /** Surat untuk disalin sendiri ke platform. Server tidak mengirimnya. */
  appeal: z
    .object({
      body: z.string(),
      evidence: z.array(z.string()),
      weakness: z.string().nullable(),
      createdAt: time,
    })
    .nullable(),
  updatedAt: time,
});
export const appealRequestSchema = z.object({
  /** Alasan penahanan dari platform, disalin apa adanya. */
  notice: z.string().trim().min(10).max(2000),
  /** Kejadian sebenarnya menurut pengguna. */
  explanation: z.string().trim().min(10).max(1000),
  scriptId: id.optional(),
});
export const commissionRequestSchema = z
  .object({
    programName: z.string().trim().min(2).max(120),
    amount: rupiah.min(1),
    deducted: rupiah.default(0),
    status: commissionSchema.shape.status,
    earnedOn: z.iso.date(),
    note: z.string().trim().max(200).default(''),
  })
  .refine(({ amount, deducted }) => deducted <= amount, {
    path: ['deducted'],
    message: 'Potongan tidak boleh lebih besar dari komisinya.',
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

export type RegisterRequest = z.infer<typeof registerRequestSchema>;
export type Program = z.infer<typeof programSchema>;
export type ProgramQuery = z.infer<typeof programQuerySchema>;
export type OwnProgramRequest = z.infer<typeof ownProgramRequestSchema>;
export type ClaimCheckRequest = z.infer<typeof claimCheckRequestSchema>;
export type Commission = z.infer<typeof commissionSchema>;
export type CommissionRequest = z.infer<typeof commissionRequestSchema>;
export type AppealRequest = z.infer<typeof appealRequestSchema>;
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
export type ScheduleRequest = z.infer<typeof scheduleRequestSchema>;
export type Connection = z.infer<typeof connectionSchema>;
