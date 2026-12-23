
alter table public.workspace_members
  drop constraint if exists workspace_members_role_check;

alter table public.workspace_members
  add constraint workspace_members_role_check
  check (role = any (array[
    'owner'::text,
    'admin'::text,
    'editor'::text,
    'photographer'::text,
    'commentator'::text,
    'viewer'::text
  ]));
