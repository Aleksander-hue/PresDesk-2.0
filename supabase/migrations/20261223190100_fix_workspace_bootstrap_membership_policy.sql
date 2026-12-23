create or replace function private.is_workspace_creator(_workspace_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select (select auth.uid()) is not null
     and exists (
       select 1
       from public.workspaces w
       where w.id = _workspace_id
         and w.created_by = (select auth.uid())
     );
$$;

revoke all on function private.is_workspace_creator(uuid) from public, anon;
grant execute on function private.is_workspace_creator(uuid) to authenticated;

drop policy if exists workspace_members_self_owner_insert on public.workspace_members;
create policy workspace_members_self_owner_insert
on public.workspace_members
for insert to authenticated
with check (
  user_id = (select auth.uid())
  and role = 'owner'
  and (select private.is_workspace_creator(workspace_id))
);
