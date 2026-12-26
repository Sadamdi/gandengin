alter table videos
  add column if not exists attempts int not null default 0,
  add column if not exists available_at timestamptz not null default now(),
  add column if not exists locked_at timestamptz,
  add column if not exists idempotency_key text;

create index if not exists videos_queue_idx
  on videos (available_at, created_at)
  where status = 'queued';

create unique index if not exists videos_idempotency_idx
  on videos (user_id, idempotency_key)
  where idempotency_key is not null;
