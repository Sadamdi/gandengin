import type { Program, ProgramQuery } from '../../contract/schemas';
import { AppError } from '../../lib/errors';
import type { ProgramRepository } from './programs.repository';

export class ProgramService {
  constructor(private readonly repository: ProgramRepository) {}

  search(query: ProgramQuery): Promise<Program[]> {
    return this.repository.search(query);
  }

  async get(id: string): Promise<Program> {
    const program = await this.repository.findById(id);
    if (!program) throw new AppError('NOT_FOUND', 'Program tidak ditemukan.');
    return program;
  }
}
