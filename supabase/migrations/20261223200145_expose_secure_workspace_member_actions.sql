create or replace function public.manage_workspace_member(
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
begin
  perform private.manage_workspace_member(_workspace_id, _target_user_id, _new_role, _remove);
end;
$function$;

revoke all on function public.manage_workspace_member(uuid, uuid, text, boolean) from public;
revoke all on function public.manage_workspace_member(uuid, uuid, text, boolean) from anon;
grant execute on function public.manage_workspace_member(uuid, uuid, text, boolean) to authenticated;

create or replace function public.transfer_workspace_ownership(
  _workspace_id uuid,
  _new_owner_user_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
begin
  perform private.transfer_workspace_ownership(_workspace_id, _new_owner_user_id);
end;
$function$;

revoke all on function public.transfer_workspace_ownership(uuid, uuid) from public;
revoke all on function public.transfer_workspace_ownership(uuid, uuid) from anon;
grant execute on function public.transfer_workspace_ownership(uuid, uuid) to authenticated;