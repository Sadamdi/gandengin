create table oauth_states (
  state_hash text primary key,
  user_id text not null references users (id) on delete cascade,
  expires_at timestamptz not null
);
create index oauth_states_expires_at on oauth_states (expires_at);
