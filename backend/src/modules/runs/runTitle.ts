import type { RunRequest } from '../../contract/schemas';

const prefix = { draft_proposal: 'Proposal', draft_script: 'Naskah' } as const;

/** `programName` diisi kecuali untuk pencarian program. */
export const runTitle = (input: RunRequest, programName = '') =>
  input.kind === 'find_programs' ? `Mencari ${input.niche}` : `${prefix[input.kind]} ${programName}`;
