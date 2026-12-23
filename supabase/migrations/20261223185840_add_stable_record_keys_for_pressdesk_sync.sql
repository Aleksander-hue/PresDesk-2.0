-- Stable logical keys for safe per-record synchronization from the PressDesk client.
-- The legacy IDs inside JSON payloads are preserved across the hybrid migration.

alter table public.user_accreditations
  add column if not exists record_key text
  generated always as (coalesce(nullif(payload->>'id',''), id::text)) stored;

alter table public.workspace_fixtures
  add column if not exists record_key text
  generated always as (coalesce(nullif(payload->>'id',''), id::text)) stored;

alter table public.workspace_links
  add column if not exists record_key text
  generated always as (coalesce(nullif(payload->>'id',''), id::text)) stored;

create unique index if not exists user_accreditations_user_record_key_uidx
  on public.user_accreditations(user_id, record_key);

create unique index if not exists workspace_fixtures_workspace_record_key_uidx
  on public.workspace_fixtures(workspace_id, record_key);

create unique index if not exists workspace_links_workspace_record_key_uidx
  on public.workspace_links(workspace_id, record_key);

create index if not exists workspace_members_user_id_idx
  on public.workspace_members(user_id);
