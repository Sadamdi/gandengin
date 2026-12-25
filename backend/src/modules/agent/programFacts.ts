import type { Program } from '../../contract/schemas';

const UNKNOWN = 'tidak tercatat';

/** Data program untuk model. Yang kosong ditulis jelas supaya tidak dikira "tidak ada syarat". */
export const programFacts = (program: Program) => ({
  id: program.id,
  name: program.name.replace(/ \(contoh\)$/, ''),
  category: program.category,
  summary: program.summary,
  commission: program.commission.label,
  commissionType: program.commission.type,
  cookieDays: program.cookieDays ?? UNKNOWN,
  termsVerified: program.verified,
  restrictions: program.restrictions.length ? program.restrictions : UNKNOWN,
});
