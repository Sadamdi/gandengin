import { readFileSync } from 'node:fs';

const sections = ['umum', 'find_programs', 'draft_proposal', 'draft_script', 'check_claims', 'draft_caption', 'draft_appeal'] as const;
export type Task = Exclude<(typeof sections)[number], 'umum'>;
export type Persona = Record<Task, string>;

/** Berkas berisi bagian "# umum" dan satu bagian untuk tiap tugas. Contohnya di persona.example.md. */
export function parsePersona(text: string): Persona {
  const found = new Map<string, string>();
  for (const part of text.split(/^# /m).slice(1)) {
    const end = part.indexOf('\n');
    found.set(part.slice(0, end).trim(), part.slice(end + 1).trim());
  }
  const missing = sections.filter((name) => !found.get(name));
  if (missing.length) throw new Error(`Bagian persona belum diisi: ${missing.join(', ')}`);
  const build = (task: Task) => `${found.get('umum')}\n\n${found.get(task)}`;
  return {
    find_programs: build('find_programs'),
    draft_proposal: build('draft_proposal'),
    draft_script: build('draft_script'),
    check_claims: build('check_claims'),
    draft_caption: build('draft_caption'),
    draft_appeal: build('draft_appeal'),
  };
}

export const loadPersona = (path: string) => parsePersona(readFileSync(path, 'utf8'));
