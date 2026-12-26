import type { Program, ProgramQuery } from '../../contract/schemas';
import { categoryOf } from './topics';

/** Sumber data program. Sumber MCP nanti cukup memenuhi bentuk ini. */
export interface ProgramRepository {
  search(query: ProgramQuery): Promise<Program[]>;
  findById(id: string): Promise<Program | null>;
}

const IGNORED_WORDS = new Set(['anak', 'buat', 'dan', 'dari', 'di', 'ke', 'untuk', 'yang']);

export class SampleProgramRepository implements ProgramRepository {
  constructor(private readonly programs: Program[]) {}

  async search({ q, category }: ProgramQuery): Promise<Program[]> {
    const words = (q ?? '')
      .toLowerCase()
      .split(/[^\p{L}\p{N}]+/u)
      .filter((word) => word && !IGNORED_WORDS.has(word));
    const scored = this.programs
      .filter((program) => !category || program.category === category)
      .map((program) => {
        const text = `${program.name} ${program.category} ${program.summary}`.toLowerCase();
        // Kata pendek harus utuh, supaya "tas" tidak cocok dengan "kualitas".
        const tokens = new Set(text.split(/[^\p{L}\p{N}]+/u));
        const matches = (word: string) =>
          (word.length > 3 ? text.includes(word) : tokens.has(word)) ||
          categoryOf(word) === program.category;
        return { program, score: words.filter(matches).length };
      });
    // Orang menulis "alat masak kos", bukan kata yang persis ada di data. Kalau tidak ada
    // yang memuat semua katanya, tampilkan yang paling banyak cocok.
    const exact = scored.filter(({ score }) => score === words.length);
    const found = exact.length
      ? exact
      : scored.filter(({ score }) => score > 0).sort((a, b) => b.score - a.score);
    return found.map(({ program }) => program);
  }

  async findById(id: string): Promise<Program | null> {
    return this.programs.find((program) => program.id === id) ?? null;
  }
}
