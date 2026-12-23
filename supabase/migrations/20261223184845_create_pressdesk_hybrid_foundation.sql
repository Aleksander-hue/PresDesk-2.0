
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

create table if not exists public.workspaces (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(btrim(name)) between 2 and 80),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.workspace_members (
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','admin','editor','photographer','viewer')),
  created_at timestamptz not null default now(),
  primary key (workspace_id, user_id)
);
create index if not exists workspace_members_user_id_idx on public.workspace_members(user_id);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  editorial text not null default '',
  card_number text not null default '',
  card_image_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_accreditations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb check (jsonb_typeof(payload) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists user_accreditations_user_id_idx on public.user_accreditations(user_id);

create table if not exists public.workspace_fixtures (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb check (jsonb_typeof(payload) = 'object'),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists workspace_fixtures_workspace_id_idx on public.workspace_fixtures(workspace_id);

create table if not exists public.workspace_links (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb check (jsonb_typeof(payload) = 'object'),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists workspace_links_workspace_id_idx on public.workspace_links(workspace_id);

create or replace function private.is_workspace_member(_workspace_id uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.workspace_members wm
    where wm.workspace_id = _workspace_id
      and wm.user_id = (select auth.uid())
  );
$$;

create or replace function private.has_workspace_role(_workspace_id uuid, _roles text[])
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.workspace_members wm
    where wm.workspace_id = _workspace_id
      and wm.user_id = (select auth.uid())
      and wm.role = any(_roles)
  );
$$;

revoke all on function private.is_workspace_member(uuid) from public;
revoke all on function private.has_workspace_role(uuid, text[]) from public;
grant execute on function private.is_workspace_member(uuid) to authenticated;
grant execute on function private.has_workspace_role(uuid, text[]) to authenticated;

create or replace function public.create_workspace(_name text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  _workspace_id uuid;
  _user_id uuid := auth.uid();
begin
  if _user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if _name is null or char_length(btrim(_name)) not between 2 and 80 then
    raise exception 'Workspace name must contain 2 to 80 characters' using errcode = '22023';
  end if;

  insert into public.workspaces(name, created_by)
  values (btrim(_name), _user_id)
  returning id into _workspace_id;

  insert into public.workspace_members(workspace_id, user_id, role)
  values (_workspace_id, _user_id, 'owner');

  return _workspace_id;
end;
$$;
revoke all on function public.create_workspace(text) from public, anon;
grant execute on function public.create_workspace(text) to authenticated;

alter table public.workspaces enable row level security;
alter table public.workspace_members enable row level security;
alter table public.profiles enable row level security;
alter table public.user_accreditations enable row level security;
alter table public.workspace_fixtures enable row level security;
alter table public.workspace_links enable row level security;

revoke all on public.workspaces, public.workspace_members, public.profiles,
  public.user_accreditations, public.workspace_fixtures, public.workspace_links
from anon, authenticated;

grant select, update on public.workspaces to authenticated;
grant select on public.workspace_members to authenticated;
grant insert, update, delete on public.workspace_members to authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.user_accreditations to authenticated;
grant select, insert, update, delete on public.workspace_fixtures to authenticated;
grant select, insert, update, delete on public.workspace_links to authenticated;

drop policy if exists workspaces_member_select on public.workspaces;
create policy workspaces_member_select on public.workspaces
for select to authenticated
using ((select private.is_workspace_member(id)));

drop policy if exists workspaces_owner_update on public.workspaces;
create policy workspaces_owner_update on public.workspaces
for update to authenticated
using ((select private.has_workspace_role(id, array['owner','admin'])))
with check ((select private.has_workspace_role(id, array['owner','admin'])));

drop policy if exists workspace_members_member_select on public.workspace_members;
create policy workspace_members_member_select on public.workspace_members
for select to authenticated
using ((select private.is_workspace_member(workspace_id)));

drop policy if exists workspace_members_admin_insert on public.workspace_members;
create policy workspace_members_admin_insert on public.workspace_members
for insert to authenticated
with check ((select private.has_workspace_role(workspace_id, array['owner','admin'])));

drop policy if exists workspace_members_admin_update on public.workspace_members;
create policy workspace_members_admin_update on public.workspace_members
for update to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin'])))
with check ((select private.has_workspace_role(workspace_id, array['owner','admin'])));

drop policy if exists workspace_members_owner_delete on public.workspace_members;
create policy workspace_members_owner_delete on public.workspace_members
for delete to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner'])));

drop policy if exists profiles_self_access on public.profiles;
create policy profiles_self_access on public.profiles
for all to authenticated
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

drop policy if exists user_accreditations_self_access on public.user_accreditations;
create policy user_accreditations_self_access on public.user_accreditations
for all to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists workspace_fixtures_member_read on public.workspace_fixtures;
create policy workspace_fixtures_member_read on public.workspace_fixtures
for select to authenticated
using ((select private.is_workspace_member(workspace_id)));

drop policy if exists workspace_fixtures_editor_write on public.workspace_fixtures;
create policy workspace_fixtures_editor_write on public.workspace_fixtures
for all to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])))
with check ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])));

drop policy if exists workspace_links_member_read on public.workspace_links;
create policy workspace_links_member_read on public.workspace_links
for select to authenticated
using ((select private.is_workspace_member(workspace_id)));

drop policy if exists workspace_links_editor_write on public.workspace_links;
create policy workspace_links_editor_write on public.workspace_links
for all to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])))
with check ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('pressdesk-private', 'pressdesk-private', false, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

do $$
begin
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='pressdesk_private_select_own') then
    create policy pressdesk_private_select_own on storage.objects
    for select to authenticated
    using (bucket_id = 'pressdesk-private' and (storage.foldername(name))[1] = (select auth.uid())::text);
  end if;
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='pressdesk_private_insert_own') then
    create policy pressdesk_private_insert_own on storage.objects
    for insert to authenticated
    with check (bucket_id = 'pressdesk-private' and (storage.foldername(name))[1] = (select auth.uid())::text);
  end if;
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='pressdesk_private_update_own') then
    create policy pressdesk_private_update_own on storage.objects
    for update to authenticated
    using (bucket_id = 'pressdesk-private' and (storage.foldername(name))[1] = (select auth.uid())::text)
    with check (bucket_id = 'pressdesk-private' and (storage.foldername(name))[1] = (select auth.uid())::text);
  end if;
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='pressdesk_private_delete_own') then
    create policy pressdesk_private_delete_own on storage.objects
    for delete to authenticated
    using (bucket_id = 'pressdesk-private' and (storage.foldername(name))[1] = (select auth.uid())::text);
  end if;
end $$;

revoke execute on function public.rls_auto_enable() from public, anon, authenticated;
