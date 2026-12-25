alter table approvals add column reason text;
create index approvals_proposal_id on approvals (proposal_id, created_at desc);
