alter table runs
  add column if not exists attempts int not null default 0,
  add column if not exists locked_at timestamptz;

create index if not exists runs_queue_idx
  on runs (created_at)
  where status = 'running';
