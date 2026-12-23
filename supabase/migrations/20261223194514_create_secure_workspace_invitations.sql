
create table public.workspace_invitations (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  email text not null check (email = lower(btrim(email)) and length(email) between 3 and 320),
  role text not null check (role = any (array['admin','editor','photographer','commentator','viewer']::text[])),
  token_hash text not null unique check (token_hash ~ '^[0-9a-f]{64}$'),
  invited_by uuid references auth.users(id) on delete set null,
  expires_at timestamptz not null,
  accepted_at timestamptz,
  accepted_by uuid references auth.users(id) on delete set null,
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  constraint workspace_invitations_expiry_check check (expires_at > created_at),
  constraint workspace_invitations_terminal_state_check check (not (accepted_at is not null and revoked_at is not null))
);

create index workspace_invitations_workspace_created_idx
  on public.workspace_invitations (workspace_id, created_at desc);

create unique index workspace_invitations_one_pending_email_idx
  on public.workspace_invitations (workspace_id, lower(email))
  where accepted_at is null and revoked_at is null;

alter table public.workspace_invitations enable row level security;

revoke all on table public.workspace_invitations from public, anon, authenticated;
grant all on table public.workspace_invitations to service_role;

create or replace function public.accept_workspace_invitation(
  _token_hash text,
  _user_id uuid,
  _email text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_invitation public.workspace_invitations%rowtype;
begin
  if _token_hash is null or _token_hash !~ '^[0-9a-f]{64}$'
     or _user_id is null or _email is null then
    raise exception 'Invalid invitation request' using errcode = '22023';
  end if;

  select *
    into v_invitation
    from public.workspace_invitations
   where token_hash = _token_hash
   for update;

  if not found then
    raise exception 'Invitation is invalid or unavailable' using errcode = 'P0001';
  end if;

  if lower(v_invitation.email) <> lower(btrim(_email)) then
    raise exception 'Invitation email does not match the signed-in account' using errcode = '42501';
  end if;

  if v_invitation.accepted_at is not null then
    if v_invitation.accepted_by = _user_id then
      return jsonb_build_object(
        'status', 'already_accepted',
        'workspace_id', v_invitation.workspace_id,
        'role', v_invitation.role
      );
    end if;
    raise exception 'Invitation has already been used' using errcode = 'P0001';
  end if;

  if v_invitation.revoked_at is not null or v_invitation.expires_at <= now() then
    raise exception 'Invitation has expired or was revoked' using errcode = 'P0001';
  end if;

  insert into public.workspace_members (workspace_id, user_id, role)
  values (v_invitation.workspace_id, _user_id, v_invitation.role)
  on conflict (workspace_id, user_id) do nothing;

  update public.workspace_invitations
     set accepted_at = now(),
         accepted_by = _user_id
   where id = v_invitation.id;

  return jsonb_build_object(
    'status', 'accepted',
    'workspace_id', v_invitation.workspace_id,
    'role', v_invitation.role
  );
end;
$$;

revoke all on function public.accept_workspace_invitation(text, uuid, text) from public, anon, authenticated;
grant execute on function public.accept_workspace_invitation(text, uuid, text) to service_role;
