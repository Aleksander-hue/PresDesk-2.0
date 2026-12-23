create or replace function private.create_workspace(_name text)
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
revoke all on function private.create_workspace(text) from public, anon;
grant execute on function private.create_workspace(text) to authenticated;

create or replace function public.create_workspace(_name text)
returns uuid
language sql
security invoker
set search_path = ''
as $$
  select private.create_workspace(_name);
$$;
revoke all on function public.create_workspace(text) from public, anon;
grant execute on function public.create_workspace(text) to authenticated;
