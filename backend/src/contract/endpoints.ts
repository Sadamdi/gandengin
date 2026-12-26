import { z, type ZodType } from 'zod';
import type { ErrorCode } from '../lib/errors';
import * as s from './schemas';

export interface Endpoint {
  method: 'get' | 'post' | 'patch' | 'delete';
  path: string;
  summary: string;
  auth: boolean;
  status: 200 | 201 | 202;
  query?: z.ZodObject;
  body?: ZodType;
  data: ZodType;
  errors: ErrorCode[];
}

const list = (item: ZodType) => z.object({ items: z.array(item) });
const own: ErrorCode[] = ['UNAUTHORIZED', 'NOT_FOUND'];

/** Satu-satunya daftar endpoint. docs/openapi.json dibuat dari sini lewat `pnpm contract`. */
export const endpoints: Endpoint[] = [
  { method: 'get', path: '/health', summary: 'Cek server', auth: false, status: 200, data: s.healthSchema, errors: [] },
  { method: 'post', path: '/auth/login', summary: 'Masuk', auth: false, status: 200, body: s.loginRequestSchema, data: s.sessionSchema, errors: ['VALIDATION', 'UNAUTHORIZED', 'RATE_LIMITED'] },
  { method: 'post', path: '/auth/register', summary: 'Buat akun lalu masuk', auth: false, status: 201, body: s.registerRequestSchema, data: s.sessionSchema, errors: ['VALIDATION', 'CONFLICT', 'RATE_LIMITED'] },
  { method: 'post', path: '/auth/guest', summary: 'Buat akun coba yang dihapus setelah 7 hari', auth: false, status: 201, body: s.guestRequestSchema, data: s.sessionSchema, errors: ['VALIDATION', 'RATE_LIMITED'] },
  { method: 'post', path: '/auth/logout', summary: 'Keluar dan matikan sesi ini', auth: true, status: 200, data: z.object({}), errors: ['UNAUTHORIZED'] },
  { method: 'get', path: '/me', summary: 'Pengguna yang sedang masuk', auth: true, status: 200, data: s.userSchema, errors: ['UNAUTHORIZED'] },
  { method: 'delete', path: '/me', summary: 'Hapus akun beserta seluruh isinya', auth: true, status: 200, data: z.object({}), errors: ['UNAUTHORIZED'] },

  { method: 'get', path: '/programs', summary: 'Cari program afiliasi', auth: false, status: 200, query: s.programQuerySchema, data: list(s.programSchema), errors: ['VALIDATION'] },
  { method: 'get', path: '/programs/{id}', summary: 'Detail program', auth: false, status: 200, data: s.programSchema, errors: ['NOT_FOUND'] },

  { method: 'get', path: '/my-programs', summary: 'Produk yang ditambahkan sendiri, terbaru dulu', auth: true, status: 200, data: list(s.programSchema), errors: ['UNAUTHORIZED'] },
  { method: 'post', path: '/my-programs', summary: 'Tambah produk sendiri', auth: true, status: 201, body: s.ownProgramRequestSchema, data: s.programSchema, errors: ['VALIDATION', 'UNAUTHORIZED', 'CONFLICT'] },
  { method: 'get', path: '/my-programs/{id}', summary: 'Detail produk sendiri', auth: true, status: 200, data: s.programSchema, errors: own },
  { method: 'patch', path: '/my-programs/{id}', summary: 'Ganti isi produk sendiri', auth: true, status: 200, body: s.ownProgramRequestSchema, data: s.programSchema, errors: ['VALIDATION', ...own] },
  { method: 'delete', path: '/my-programs/{id}', summary: 'Sembunyikan produk sendiri', auth: true, status: 200, data: z.object({}), errors: own },

  { method: 'post', path: '/runs', summary: 'Beri tugas ke agent', auth: true, status: 202, body: s.runRequestSchema, data: s.runSchema, errors: ['VALIDATION', 'UNAUTHORIZED', 'NOT_FOUND', 'RATE_LIMITED'] },
  { method: 'get', path: '/runs', summary: 'Riwayat agent, terbaru dulu', auth: true, status: 200, data: list(s.runSchema), errors: ['UNAUTHORIZED'] },
  { method: 'get', path: '/runs/{id}', summary: 'Langkah dan hasil agent', auth: true, status: 200, data: s.runSchema, errors: own },

  { method: 'get', path: '/proposals', summary: 'Daftar proposal', auth: true, status: 200, data: list(s.proposalSchema), errors: ['UNAUTHORIZED'] },
  { method: 'get', path: '/proposals/{id}', summary: 'Detail proposal', auth: true, status: 200, data: s.proposalSchema, errors: own },
  { method: 'patch', path: '/proposals/{id}', summary: 'Ubah proposal', auth: true, status: 200, body: s.proposalUpdateSchema, data: s.proposalSchema, errors: ['VALIDATION', ...own, 'CONFLICT'] },
  { method: 'post', path: '/proposals/{id}/submit', summary: 'Ajukan pengiriman email', auth: true, status: 201, data: s.approvalSchema, errors: ['VALIDATION', ...own, 'CONFLICT'] },

  { method: 'get', path: '/approvals', summary: 'Daftar persetujuan', auth: true, status: 200, query: s.approvalQuerySchema, data: list(s.approvalSchema), errors: ['VALIDATION', 'UNAUTHORIZED'] },
  { method: 'get', path: '/approvals/{id}', summary: 'Detail persetujuan', auth: true, status: 200, data: s.approvalSchema, errors: own },
  { method: 'post', path: '/approvals/{id}/decision', summary: 'Setujui atau tolak', auth: true, status: 200, body: s.decisionRequestSchema, data: s.approvalSchema, errors: ['VALIDATION', ...own, 'CONFLICT'] },

  { method: 'get', path: '/scripts', summary: 'Daftar naskah', auth: true, status: 200, data: list(s.scriptSchema), errors: ['UNAUTHORIZED'] },
  { method: 'get', path: '/scripts/{id}', summary: 'Detail naskah', auth: true, status: 200, data: s.scriptSchema, errors: own },
  { method: 'patch', path: '/scripts/{id}', summary: 'Ubah naskah', auth: true, status: 200, body: s.scriptUpdateSchema, data: s.scriptSchema, errors: ['VALIDATION', ...own, 'CONFLICT'] },
  { method: 'post', path: '/scripts/{id}/check', summary: 'Periksa klaim berisiko', auth: true, status: 200, data: s.scriptSchema, errors: [...own, 'CONFLICT', 'RATE_LIMITED'] },
  { method: 'post', path: '/scripts/{id}/caption', summary: 'Buat caption dan tagar, lalu periksa klaimnya', auth: true, status: 200, data: s.scriptSchema, errors: [...own, 'CONFLICT', 'RATE_LIMITED'] },
  { method: 'patch', path: '/scripts/{id}/schedule', summary: 'Atur rencana tayang', auth: true, status: 200, body: s.scheduleRequestSchema, data: s.scriptSchema, errors: ['VALIDATION', ...own] },

  { method: 'post', path: '/claims/check', summary: 'Periksa caption atau kalimat bebas', auth: true, status: 200, body: s.claimCheckRequestSchema, data: s.claimCheckSchema, errors: ['VALIDATION', ...own, 'RATE_LIMITED'] },

  { method: 'get', path: '/commissions', summary: 'Catatan komisi, tanggal terbaru dulu', auth: true, status: 200, data: list(s.commissionSchema), errors: ['UNAUTHORIZED'] },
  { method: 'post', path: '/commissions', summary: 'Catat komisi', auth: true, status: 201, body: s.commissionRequestSchema, data: s.commissionSchema, errors: ['VALIDATION', 'UNAUTHORIZED', 'CONFLICT'] },
  { method: 'patch', path: '/commissions/{id}', summary: 'Ganti isi catatan komisi', auth: true, status: 200, body: s.commissionRequestSchema, data: s.commissionSchema, errors: ['VALIDATION', ...own] },
  { method: 'delete', path: '/commissions/{id}', summary: 'Hapus catatan komisi', auth: true, status: 200, data: z.object({}), errors: own },
  { method: 'post', path: '/commissions/{id}/appeal', summary: 'Susun surat banding untuk komisi yang ditahan', auth: true, status: 200, body: s.appealRequestSchema, data: s.commissionSchema, errors: ['VALIDATION', ...own, 'CONFLICT', 'RATE_LIMITED'] },

  { method: 'get', path: '/connections', summary: 'Akun terhubung', auth: true, status: 200, data: list(s.connectionSchema), errors: ['UNAUTHORIZED'] },
  { method: 'post', path: '/connections/email/authorize', summary: 'Mulai izin email', auth: true, status: 200, data: s.authorizeSchema, errors: ['UNAUTHORIZED', 'CONFLICT'] },
  { method: 'delete', path: '/connections/email', summary: 'Putuskan email', auth: true, status: 200, data: s.connectionSchema, errors: ['UNAUTHORIZED'] },
];
