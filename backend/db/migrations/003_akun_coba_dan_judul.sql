-- Akun coba dihapus otomatis setelah expires_at. Semua datanya ikut terhapus.
alter table users add column expires_at timestamptz;
alter table runs add column title text not null default '';
create index runs_created_at on runs (created_at);
