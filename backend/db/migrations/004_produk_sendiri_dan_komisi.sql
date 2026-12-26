alter table scripts add column program_category text not null default '';

create table own_programs (
  id text primary key,
  user_id text not null references users (id) on delete cascade,
  name text not null,
  category text not null,
  summary text not null default '',
  commission_percent numeric(5, 2) check (commission_percent between 0 and 100),
  restrictions jsonb not null default '[]',
  product_url text,
  created_at timestamptz not null default now(),
  -- Disembunyikan, bukan dihapus, supaya naskah lamanya tetap bisa diperiksa.
  hidden_at timestamptz
);
create index own_programs_user_id on own_programs (user_id, created_at desc);

create table commissions (
  id text primary key,
  user_id text not null references users (id) on delete cascade,
  program_name text not null,
  amount bigint not null check (amount > 0),
  deducted bigint not null default 0,
  status text not null check (status in ('waiting', 'paid', 'held')),
  earned_on date not null,
  note text not null default '',
  updated_at timestamptz not null default now(),
  check (deducted between 0 and amount)
);
create index commissions_user_id on commissions (user_id, earned_on desc);
