
-- Remove the legacy single-row API surface. Keep the row for a controlled,
-- explicit data migration; do not silently assign it to the first user.
do $$
declare p record;
begin
  for p in
    select policyname
    from pg_policies
    where schemaname='public' and tablename='app_data'
  loop
    execute format('drop policy if exists %I on public.app_data', p.policyname);
  end loop;
end $$;

revoke all on table public.app_data from anon, authenticated;

-- Workspace membership is readable by members, but membership mutations
-- are deliberately not exposed until invite/role-management RPCs are added.
revoke insert, update, delete on public.workspace_members from authenticated;

drop policy if exists workspace_members_admin_insert on public.workspace_members;
drop policy if exists workspace_members_admin_update on public.workspace_members;
drop policy if exists workspace_members_owner_delete on public.workspace_members;

-- Keep workspace creation as an invoker function, not a public SECURITY DEFINER.
drop function if exists public.create_workspace(text);
create policy workspaces_owner_insert on public.workspaces
for insert to authenticated
with check ((select auth.uid()) = created_by);

create policy workspace_members_self_owner_insert on public.workspace_members
for insert to authenticated
with check (
  user_id = (select auth.uid())
  and role = 'owner'
  and exists (
    select 1 from public.workspaces w
    where w.id = workspace_id and w.created_by = (select auth.uid())
  )
);

create function public.create_workspace(_name text)
returns uuid
language plpgsql
security invoker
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

-- Avoid permissive-policy overlap on SELECT: write policies exclude SELECT.
drop policy if exists workspace_fixtures_editor_write on public.workspace_fixtures;
create policy workspace_fixtures_editor_insert on public.workspace_fixtures
for insert to authenticated
with check ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])));

create policy workspace_fixtures_editor_update on public.workspace_fixtures
for update to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])))
with check ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])));

create policy workspace_fixtures_editor_delete on public.workspace_fixtures
for delete to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])));

drop policy if exists workspace_links_editor_write on public.workspace_links;
create policy workspace_links_editor_insert on public.workspace_links
for insert to authenticated
with check ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])));

create policy workspace_links_editor_update on public.workspace_links
for update to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])))
with check ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])));

create policy workspace_links_editor_delete on public.workspace_links
for delete to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor'])));

create index if not exists app_data_user_id_idx on public.app_data(user_id);
create index if not exists workspace_fixtures_created_by_idx on public.workspace_fixtures(created_by);
create index if not exists workspace_links_created_by_idx on public.workspace_links(created_by);
create index if not exists workspaces_created_by_idx on public.workspaces(created_by);
