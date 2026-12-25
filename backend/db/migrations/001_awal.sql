create table users (
  id text primary key,
  email text not null unique,
  name text not null,
  password_hash text not null,
  created_at timestamptz not null default now()
);

create table sessions (
  token_hash text primary key,
  user_id text not null references users (id) on delete cascade,
  expires_at timestamptz not null
);
create index sessions_user_id on sessions (user_id);

create table runs (
  id text primary key,
  user_id text not null references users (id) on delete cascade,
  kind text not null check (kind in ('find_programs', 'draft_proposal', 'draft_script')),
  status text not null check (status in ('running', 'succeeded', 'failed')),
  input jsonb not null,
  result jsonb,
  error_message text,
  created_at timestamptz not null default now(),
  finished_at timestamptz
);
create index runs_user_id on runs (user_id, created_at desc);

create table run_steps (
  run_id text not null references runs (id) on delete cascade,
  position int not null,
  id text not null,
  title text not null,
  tool text,
  status text not null check (status in ('pending', 'running', 'succeeded', 'failed')),
  summary text,
  primary key (run_id, position)
);

create table proposals (
  id text primary key,
  user_id text not null references users (id) on delete cascade,
  program_id text not null,
  program_name text not null,
  recipient_email text,
  subject text not null,
  body text not null,
  status text not null default 'draft'
    check (status in ('draft', 'awaiting_approval', 'sent', 'rejected', 'failed')),
  version int not null default 1,
  updated_at timestamptz not null default now()
);
create index proposals_user_id on proposals (user_id, updated_at desc);

create table approvals (
  id text primary key,
  proposal_id text not null references proposals (id) on delete cascade,
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected', 'superseded')),
  content_hash text not null,
  preview jsonb not null,
  impact text not null,
  created_at timestamptz not null default now(),
  decided_at timestamptz
);
-- Hanya satu persetujuan yang boleh menunggu untuk tiap proposal.
create unique index approvals_one_pending on approvals (proposal_id) where status = 'pending';

create table deliveries (
  id text primary key,
  -- Unik supaya satu persetujuan tidak pernah menghasilkan dua pengiriman.
  approval_id text not null unique references approvals (id) on delete cascade,
  mode text not null check (mode in ('demo', 'live')),
  status text not null check (status in ('not_started', 'running', 'succeeded', 'failed')),
  provider_message_id text,
  message text,
  created_at timestamptz not null default now()
);

create table scripts (
  id text primary key,
  user_id text not null references users (id) on delete cascade,
  program_id text not null,
  program_name text not null,
  duration_seconds int not null,
  scenes jsonb not null,
  findings jsonb not null default '[]',
  checked_at timestamptz,
  version int not null default 1,
  updated_at timestamptz not null default now()
);
create index scripts_user_id on scripts (user_id, updated_at desc);

create table connections (
  user_id text not null references users (id) on delete cascade,
  provider text not null,
  account_email text not null,
  encrypted_token text not null,
  scopes text not null,
  primary key (user_id, provider)
);

-- Alamat server yang berubah tiap terowongan dinyalakan ulang. Dibaca gerbang publik.
create table service_addresses (
  name text primary key,
  url text not null,
  updated_at timestamptz not null default now()
);
