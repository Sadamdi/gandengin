import { z } from 'zod';
import type { Program, ProgramQuery } from '../../contract/schemas';
import type { McpClient } from '../../lib/mcpClient';
import type { ProgramRepository } from './programs.repository';
import { registryQuery } from './topics';

export const registryTools = ['search_programs', 'get_program'] as const;

const MAX_RESULTS = 15;
const CACHE_MS = 10 * 60 * 1000;
const CACHE_SIZE = 200;

const entrySchema = z.object({
  slug: z.string().min(1).max(80),
  name: z.string(),
  category: z.string(),
  shortDescription: z.string().default(''),
  commission: z.object({
    type: z.enum(['recurring', 'one-time', 'tiered', 'hybrid']),
    mode: z.string(),
    value: z.number().nullish(),
    rate: z.union([z.string(), z.number()]).nullish(),
    currency: z.string().nullish(),
  }),
  cookieDays: z.number().int().min(0).nullish(),
  verified: z.boolean().default(false),
  restrictions: z.array(z.string()).nullish(),
  signupUrl: z.url({ protocol: /^https?$/ }).nullish().catch(null),
});

function commissionLabel({ mode, value, rate, currency }: z.infer<typeof entrySchema>['commission']) {
  if (mode === 'percentage' && value != null) return `${value}%`;
  if (mode === 'flat' && value != null) return `${currency ?? ''} ${value}`.trim();
  const text = mode === 'unknown' ? '' : String(rate ?? '').trim();
  return text ? text.slice(0, 80) : 'Tidak dicantumkan';
}

/** Kolom lain dari registri sengaja dibuang, termasuk saran yang ditujukan untuk AI. */
function toProgram(value: unknown): Program | null {
  const parsed = entrySchema.safeParse(value);
  if (!parsed.success) return null;
  const { commission, ...entry } = parsed.data;
  return {
    id: entry.slug,
    source: 'registry',
    isSample: false,
    name: entry.name.slice(0, 120),
    category: entry.category.slice(0, 80),
    summary: entry.shortDescription.slice(0, 400),
    commission: {
      type: commission.type,
      label: commissionLabel(commission),
      percent:
        commission.mode === 'percentage' && commission.value != null && commission.value <= 100
          ? commission.value
          : null,
    },
    cookieDays: entry.cookieDays ?? null,
    verified: entry.verified,
    restrictions: (entry.restrictions ?? []).slice(0, 10).map((text) => text.slice(0, 300)),
    signupUrl: entry.signupUrl ?? null,
  };
}

/** Program dari registri publik lewat MCP. Hasilnya disimpan sebentar supaya tidak membebani registri. */
export class RegistryProgramRepository implements ProgramRepository {
  private readonly cache = new Map<string, { value: unknown; until: number }>();

  constructor(private readonly mcp: Pick<McpClient, 'call'>) {}

  async search({ q, category }: ProgramQuery): Promise<Program[]> {
    if (!q && !category) return [];
    const data = await this.call('search_programs', {
      ...(q && { query: registryQuery(q) }),
      ...(category && { category }),
    });
    const programs = z.object({ programs: z.array(z.unknown()) }).safeParse(data);
    if (!programs.success) throw new Error('Jawaban registri tidak dikenali.');
    return programs.data.programs
      .map(toProgram)
      .filter((program) => program !== null)
      .slice(0, MAX_RESULTS);
  }

  async findById(id: string): Promise<Program | null> {
    const data = await this.call('get_program', { slug: id });
    const wrapped = z.object({ program: z.unknown() }).safeParse(data);
    return toProgram(wrapped.success && wrapped.data.program ? wrapped.data.program : data);
  }

  private async call(tool: (typeof registryTools)[number], args: Record<string, string>) {
    const key = `${tool} ${JSON.stringify(args)}`;
    const saved = this.cache.get(key);
    if (saved && saved.until > Date.now()) return saved.value;
    const value = await this.mcp.call(tool, args);
    if (this.cache.size >= CACHE_SIZE) this.cache.delete(this.cache.keys().next().value!);
    this.cache.set(key, { value, until: Date.now() + CACHE_MS });
    return value;
  }
}

/** Data contoh lebih dulu, lalu registri. Kalau registri mati, pencarian tetap memberi data contoh. */
export class CombinedProgramRepository implements ProgramRepository {
  constructor(
    private readonly samples: ProgramRepository,
    private readonly registry: ProgramRepository,
    private readonly onRegistryError: (error: unknown) => void,
  ) {}

  async search(query: ProgramQuery): Promise<Program[]> {
    const [samples, registry] = await Promise.all([
      this.samples.search(query),
      this.registry.search(query).catch((error: unknown) => {
        this.onRegistryError(error);
        return [];
      }),
    ]);
    return [...samples, ...registry];
  }

  async findById(id: string): Promise<Program | null> {
    return (await this.samples.findById(id)) ?? this.registry.findById(id);
  }
}
