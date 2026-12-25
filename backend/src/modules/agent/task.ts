/** Mencatat satu langkah yang tampil di aplikasi, lalu menjalankan pekerjaannya. */
export type StepRunner = <T>(
  title: string,
  tool: string | null,
  work: () => Promise<{ value: T; summary: string }>,
) => Promise<T>;

export interface TaskContext {
  step: StepRunner;
  signal: AbortSignal;
}
