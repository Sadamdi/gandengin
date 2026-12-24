import type { Program, ProgramQuery } from '../../contract/schemas';

/** Sumber data program. Sumber MCP nanti cukup memenuhi bentuk ini. */
export interface ProgramRepository {
  search(query: ProgramQuery): Promise<Program[]>;
  findById(id: string): Promise<Program | null>;
}

export class SampleProgramRepository implements ProgramRepository {
  constructor(private readonly programs: Program[]) {}

  async search({ q, category }: ProgramQuery): Promise<Program[]> {
    const words = (q ?? '').toLowerCase().split(/\s+/).filter(Boolean);
    return this.programs.filter((program) => {
      if (category && program.category !== category) return false;
      const text = `${program.name} ${program.category} ${program.summary}`.toLowerCase();
      return words.every((word) => text.includes(word));
    });
  }

  async findById(id: string): Promise<Program | null> {
    return this.programs.find((program) => program.id === id) ?? null;
  }
}
