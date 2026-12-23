
create or replace function private.manage_workspace_member(
  _workspace_id uuid,
  _target_user_id uuid,
  _new_role text default null,
  _remove boolean default false
)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare
  _actor uuid := (select auth.uid());
  _actor_role text;
  _target_role text;
begin
  if _actor is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if _workspace_id is null or _target_user_id is null then
    raise exception 'Workspace and target user are required' using errcode = '22023';
  end if;
  if _remove = (_new_role is not null) then
    raise exception 'Specify either a new role or removal' using errcode = '22023';
  end if;
  if _new_role is not null and _new_role not in ('admin','editor','photographer','commentator','viewer') then
    raise exception 'Invalid member role' using errcode = '22023';
  end if;

  perform 1 from public.workspaces w
   where w.id = _workspace_id
   for update;
  if not found then
    raise exception 'Workspace not found' using errcode = 'P0002';
  end if;

  select wm.role into _actor_role
    from public.workspace_members wm
   where wm.workspace_id = _workspace_id and wm.user_id = _actor
   for update;
  if _actor_role not in ('owner','admin') or _actor_role is null then
    raise exception 'Insufficient workspace permissions' using errcode = '42501';
  end if;

  select wm.role into _target_role
    from public.workspace_members wm
   where wm.workspace_id = _workspace_id and wm.user_id = _target_user_id
   for update;
  if _target_role is null then
    raise exception 'Member not found' using errcode = 'P0002';
  end if;
  if _target_role = 'owner' then
    raise exception 'Ownership can only be changed through ownership transfer' using errcode = '42501';
  end if;
  if _actor_role = 'admin' and (_target_role = 'admin' or _new_role = 'admin') then
    raise exception 'Admins cannot manage admins or assign the admin role' using errcode = '42501';
  end if;
  if _target_user_id = _actor and _new_role = 'owner' then
    raise exception 'Ownership transfer is required' using errcode = '42501';
  end if;

  if _remove then
    delete from public.workspace_members
     where workspace_id = _workspace_id and user_id = _target_user_id;
  else
    update public.workspace_members
       set role = _new_role
     where workspace_id = _workspace_id and user_id = _target_user_id;
  end if;
end;
$function$;

create or replace function private.transfer_workspace_ownership(
  _workspace_id uuid,
  _new_owner_user_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare
  _actor uuid := (select auth.uid());
  _actor_role text;
  _target_role text;
begin
  if _actor is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if _workspace_id is null or _new_owner_user_id is null or _new_owner_user_id = _actor then
    raise exception 'A different target member is required' using errcode = '22023';
  end if;

  perform 1 from public.workspaces w
   where w.id = _workspace_id
   for update;
  if not found then
    raise exception 'Workspace not found' using errcode = 'P0002';
  end if;

  select wm.role into _actor_role
    from public.workspace_members wm
   where wm.workspace_id = _workspace_id and wm.user_id = _actor
   for update;
  if _actor_role is distinct from 'owner' then
    raise exception 'Only the current owner can transfer ownership' using errcode = '42501';
  end if;

  select wm.role into _target_role
    from public.workspace_members wm
   where wm.workspace_id = _workspace_id and wm.user_id = _new_owner_user_id
   for update;
  if _target_role is null then
    raise exception 'Target must already be a workspace member' using errcode = 'P0002';
  end if;

  update public.workspace_members
     set role = 'admin'
   where workspace_id = _workspace_id and user_id = _actor;
  update public.workspace_members
     set role = 'owner'
   where workspace_id = _workspace_id and user_id = _new_owner_user_id;
end;
$function$;

revoke all on function private.manage_workspace_member(uuid, uuid, text, boolean) from public, anon;
revoke all on function private.transfer_workspace_ownership(uuid, uuid) from public, anon;
grant execute on function private.manage_workspace_member(uuid, uuid, text, boolean) to authenticated;
grant execute on function private.transfer_workspace_ownership(uuid, uuid) to authenticated;
