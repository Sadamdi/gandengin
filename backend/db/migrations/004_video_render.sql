create table videos (
  id text primary key,
  user_id text not null references users (id) on delete cascade,
  script_id text not null references scripts (id) on delete cascade,
  status text not null check (status in ('queued', 'running', 'succeeded', 'cancelled', 'failed')),
  progress int not null default 0 check (progress between 0 and 100),
  storage_key text,
  error_message text,
  created_at timestamptz not null default now(),
  finished_at timestamptz
);
create index videos_user_id on videos (user_id, created_at desc);
