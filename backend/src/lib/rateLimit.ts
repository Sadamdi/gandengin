import { AppError } from './errors';

/** Penghitung di memori. Cukup karena servernya satu; hitungannya mulai lagi saat server menyala ulang. */
export class RateLimit {
  private readonly entries = new Map<string, { count: number; until: number }>();

  constructor(
    private readonly max: number,
    private readonly windowMs: number,
    private readonly message: string,
  ) {}

  check(key: string) {
    const entry = this.entries.get(key);
    if (entry && entry.until > Date.now() && entry.count >= this.max) {
      throw new AppError('RATE_LIMITED', this.message);
    }
  }

  count(key: string) {
    const now = Date.now();
    for (const [old, { until }] of this.entries) if (until <= now) this.entries.delete(old);
    const entry = this.entries.get(key) ?? { count: 0, until: now + this.windowMs };
    this.entries.set(key, { ...entry, count: entry.count + 1 });
  }

  reset(key: string) {
    this.entries.delete(key);
  }
}
