alter table scripts
  add column caption jsonb,
  add column publish_at timestamptz,
  add column published_at timestamptz;

alter table commissions add column appeal jsonb;
