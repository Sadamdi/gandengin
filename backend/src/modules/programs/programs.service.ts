import type { Program, ProgramQuery } from '../../contract/schemas';
import { AppError } from '../../lib/errors';
import type { OwnProgramRepository } from './ownPrograms.repository';
import type { ProgramRepository } from './programs.repository';

export class ProgramService {
  constructor(
    private readonly repository: ProgramRepository,
    private readonly own?: Pick<OwnProgramRepository, 'owns' | 'get'>,
  ) {}

  search(query: ProgramQuery): Promise<Program[]> {
    return this.repository.search(query);
  }

  async get(id: string): Promise<Program> {
    const program = await this.repository.findById(id);
    if (!program) throw new AppError('NOT_FOUND', 'Program tidak ditemukan.');
    return program;
  }

  /** Termasuk produk yang hanya boleh dilihat pemiliknya. */
  getFor(userId: string, id: string): Promise<Program> {
    return this.own?.owns(id) ? this.own.get(userId, id) : this.get(id);
  }
}
