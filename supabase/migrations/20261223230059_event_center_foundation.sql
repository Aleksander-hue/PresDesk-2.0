-- Event Center foundation. Generated via `supabase migration new event_center_foundation`.
-- Validated on a local Supabase stack (PostgreSQL 17) with pgTAP RLS tests.


-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.workspace_event_assignments (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete restrict,
  fixture_key text not null,
  user_id uuid not null,
  event_role text not null check (event_role in ('photographer', 'commentator', 'editor')),
  notes text check (notes is null or char_length(notes) <= 1000),
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  constraint workspace_event_assignments_member_fkey
    foreign key (workspace_id, user_id)
    references public.workspace_members(workspace_id, user_id)
    on update restrict on delete cascade,
  constraint workspace_event_assignments_fixture_fkey
    foreign key (workspace_id, fixture_key)
    references public.workspace_fixtures(workspace_id, record_key)
    on update restrict on delete restrict,
  constraint workspace_event_assignments_unique
    unique (workspace_id, fixture_key, user_id, event_role)
);

create index workspace_event_assignments_fixture_idx
  on public.workspace_event_assignments(workspace_id, fixture_key);
create index workspace_event_assignments_user_idx
  on public.workspace_event_assignments(user_id);
create index workspace_event_assignments_member_idx
  on public.workspace_event_assignments(workspace_id, user_id);

create table public.workspace_event_checklist_templates (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  title text not null check (char_length(btrim(title)) between 1 and 240),
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create index workspace_event_checklist_templates_order_idx
  on public.workspace_event_checklist_templates(workspace_id, is_active, sort_order);

create table public.workspace_event_checklist_items (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete restrict,
  fixture_key text not null,
  source_template_id uuid references public.workspace_event_checklist_templates(id) on delete set null,
  title text not null check (char_length(btrim(title)) between 1 and 240),
  is_completed boolean not null default false,
  completed_by uuid references auth.users(id) on delete set null,
  completed_at timestamptz,
  sort_order integer not null default 0,
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  constraint workspace_event_checklist_items_fixture_fkey
    foreign key (workspace_id, fixture_key)
    references public.workspace_fixtures(workspace_id, record_key)
    on update restrict on delete restrict,
  constraint workspace_event_checklist_items_template_unique
    unique (workspace_id, fixture_key, source_template_id),
  constraint workspace_event_checklist_items_completion_consistent
    check (
      (is_completed and completed_at is not null)
      or
      (not is_completed and completed_by is null and completed_at is null)
    )
);

create index workspace_event_checklist_items_order_idx
  on public.workspace_event_checklist_items(workspace_id, fixture_key, sort_order);

create table public.workspace_event_tasks (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete restrict,
  fixture_key text not null,
  title text not null check (char_length(btrim(title)) between 1 and 240),
  description text check (description is null or char_length(description) <= 5000),
  assigned_to uuid,
  due_at timestamptz,
  priority text not null default 'normal' check (priority in ('low', 'normal', 'high')),
  status text not null default 'todo' check (status in ('todo', 'in_progress', 'done')),
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint workspace_event_tasks_assignee_member_fkey
    foreign key (workspace_id, assigned_to)
    references public.workspace_members(workspace_id, user_id)
    on update restrict on delete set null (assigned_to),
  constraint workspace_event_tasks_fixture_fkey
    foreign key (workspace_id, fixture_key)
    references public.workspace_fixtures(workspace_id, record_key)
    on update restrict on delete restrict
);

create index workspace_event_tasks_fixture_idx
  on public.workspace_event_tasks(workspace_id, fixture_key);
create index workspace_event_tasks_assignee_status_idx
  on public.workspace_event_tasks(workspace_id, assigned_to, status);
create index workspace_event_tasks_workspace_due_idx
  on public.workspace_event_tasks(workspace_id, due_at);

create table public.workspace_event_reports (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete restrict,
  fixture_key text not null,
  summary text check (summary is null or char_length(summary) <= 10000),
  execution_status text not null default 'pending'
    check (execution_status in ('pending', 'completed', 'partially_completed', 'cancelled')),
  team_summary text check (team_summary is null or char_length(team_summary) <= 5000),
  notes text check (notes is null or char_length(notes) <= 10000),
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint workspace_event_reports_fixture_fkey
    foreign key (workspace_id, fixture_key)
    references public.workspace_fixtures(workspace_id, record_key)
    on update restrict on delete restrict,
  constraint workspace_event_reports_one_per_fixture
    unique (workspace_id, fixture_key),
  constraint workspace_event_reports_id_workspace_unique
    unique (id, workspace_id)
);

create table public.workspace_event_report_publications (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete restrict,
  report_id uuid not null,
  title text not null check (char_length(btrim(title)) between 1 and 240),
  url text not null check (
    char_length(url) <= 2048 and url ~* '^https?://'
  ),
  publication_type text not null default 'other'
    check (publication_type in ('article', 'social', 'other')),
  created_at timestamptz not null default now(),
  constraint workspace_event_report_publications_report_fkey
    foreign key (report_id, workspace_id)
    references public.workspace_event_reports(id, workspace_id)
    on update restrict on delete cascade
);

create index workspace_event_report_publications_report_idx
  on public.workspace_event_report_publications(report_id, workspace_id);

create table public.workspace_event_accreditation_shares (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete restrict,
  fixture_key text not null,
  user_id uuid not null,
  status text not null check (status in ('pending', 'accepted', 'rejected')),
  shared_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint workspace_event_accreditation_shares_member_fkey
    foreign key (workspace_id, user_id)
    references public.workspace_members(workspace_id, user_id)
    on update restrict on delete cascade,
  constraint workspace_event_accreditation_shares_fixture_fkey
    foreign key (workspace_id, fixture_key)
    references public.workspace_fixtures(workspace_id, record_key)
    on update restrict on delete restrict,
  constraint workspace_event_accreditation_shares_unique
    unique (workspace_id, fixture_key, user_id)
);

create index workspace_event_accreditation_shares_fixture_idx
  on public.workspace_event_accreditation_shares(workspace_id, fixture_key);
create index workspace_event_accreditation_shares_member_idx
  on public.workspace_event_accreditation_shares(workspace_id, user_id);

comment on table public.workspace_event_accreditation_shares is
  'Contains only a status voluntarily shared by the user; never store application payloads or documents here.';

-- ---------------------------------------------------------------------------
-- Triggers
-- ---------------------------------------------------------------------------

create or replace function private.set_event_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $function$
begin
  new.updated_at := pg_catalog.now();
  return new;
end;
$function$;

create or replace function private.set_event_checklist_completion()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $function$
begin
  if tg_op = 'INSERT' then
    if new.is_completed then
      new.completed_by := (select auth.uid());
      new.completed_at := pg_catalog.now();
    else
      new.completed_by := null;
      new.completed_at := null;
    end if;
  elsif new.is_completed is distinct from old.is_completed then
    if new.is_completed then
      new.completed_by := (select auth.uid());
      new.completed_at := pg_catalog.now();
    else
      new.completed_by := null;
      new.completed_at := null;
    end if;
  end if;
  return new;
end;
$function$;

create trigger workspace_event_checklist_completion_trg
before insert or update of is_completed
on public.workspace_event_checklist_items
for each row execute function private.set_event_checklist_completion();

create trigger workspace_event_tasks_updated_at_trg
before update on public.workspace_event_tasks
for each row execute function private.set_event_updated_at();

create trigger workspace_event_reports_updated_at_trg
before update on public.workspace_event_reports
for each row execute function private.set_event_updated_at();

create trigger workspace_event_accreditation_shares_updated_at_trg
before update on public.workspace_event_accreditation_shares
for each row execute function private.set_event_updated_at();

-- ---------------------------------------------------------------------------
-- Narrow privileged operations. These functions are private; public wrappers
-- below are SECURITY INVOKER and expose only these validated operations.
-- ---------------------------------------------------------------------------

create or replace function private.initialize_workspace_event_checklist(
  _workspace_id uuid,
  _fixture_key text
)
returns integer
language plpgsql
security definer
set search_path = ''
as $function$
declare
  inserted_count integer := 0;
begin
  if (select auth.uid()) is null
     or not private.has_workspace_role(_workspace_id, array['owner', 'admin', 'editor']::text[]) then
    raise exception 'Insufficient workspace permissions' using errcode = '42501';
  end if;

  if not exists (
    select 1 from public.workspace_fixtures wf
    where wf.workspace_id = _workspace_id and wf.record_key = _fixture_key
  ) then
    raise exception 'Event not found in workspace' using errcode = '23503';
  end if;

  if not exists (
    select 1 from public.workspace_event_checklist_templates t
    where t.workspace_id = _workspace_id
  ) then
    insert into public.workspace_event_checklist_templates
      (workspace_id, title, sort_order, is_active, created_by)
    select _workspace_id, seed.title, seed.sort_order, true, (select auth.uid())
    from unnest(array[
      'Potwierdź termin i miejsce',
      'Sprawdź wymagania akredytacyjne',
      'Przygotuj sprzęt i materiały',
      'Ustal podział obowiązków',
      'Przygotuj plan publikacji'
    ]::text[]) with ordinality as seed(title, sort_order);
  end if;

  insert into public.workspace_event_checklist_items
    (workspace_id, fixture_key, source_template_id, title, sort_order, created_by)
  select _workspace_id, _fixture_key, t.id, t.title, t.sort_order, (select auth.uid())
  from public.workspace_event_checklist_templates t
  where t.workspace_id = _workspace_id and t.is_active
  on conflict (workspace_id, fixture_key, source_template_id) do nothing;

  get diagnostics inserted_count = row_count;
  return inserted_count;
end;
$function$;

create or replace function private.update_workspace_event_checklist_item(
  _item_id uuid,
  _title text,
  _sort_order integer
)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare
  target_workspace uuid;
begin
  if (select auth.uid()) is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select i.workspace_id into target_workspace
  from public.workspace_event_checklist_items i
  where i.id = _item_id;

  if target_workspace is null
     or not private.has_workspace_role(target_workspace, array['owner', 'admin', 'editor']::text[]) then
    raise exception 'Insufficient workspace permissions' using errcode = '42501';
  end if;

  update public.workspace_event_checklist_items
  set title = _title, sort_order = _sort_order
  where id = _item_id;
end;
$function$;

create or replace function private.update_workspace_event_task(
  _task_id uuid,
  _title text,
  _description text,
  _assigned_to uuid,
  _due_at timestamptz,
  _priority text,
  _status text
)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare
  target_workspace uuid;
begin
  if (select auth.uid()) is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select t.workspace_id into target_workspace
  from public.workspace_event_tasks t
  where t.id = _task_id;

  if target_workspace is null
     or not private.has_workspace_role(target_workspace, array['owner', 'admin', 'editor']::text[]) then
    raise exception 'Insufficient workspace permissions' using errcode = '42501';
  end if;

  if _assigned_to is not null and not exists (
    select 1 from public.workspace_members wm
    where wm.workspace_id = target_workspace and wm.user_id = _assigned_to
  ) then
    raise exception 'Assignee must belong to this workspace' using errcode = '23503';
  end if;

  update public.workspace_event_tasks
  set title = _title,
      description = _description,
      assigned_to = _assigned_to,
      due_at = _due_at,
      priority = _priority,
      status = _status
  where id = _task_id;
end;
$function$;

-- Expose only the member display name and workspace role to workspace peers.
-- Profiles remain private; this function never returns card numbers or image paths.
create or replace function private.get_workspace_event_member_directory(
  _workspace_id uuid
)
returns table(member_user_id uuid, display_name text, workspace_role text)
language plpgsql
stable
security definer
set search_path = ''
as $function$
begin
  if (select auth.uid()) is null
     or not private.is_workspace_member(_workspace_id) then
    raise exception 'Workspace membership required' using errcode = '42501';
  end if;

  return query
  select
    wm.user_id,
    coalesce(nullif(pg_catalog.btrim(p.full_name), ''), 'Członek redakcji') as display_name,
    wm.role
  from public.workspace_members wm
  left join public.profiles p on p.id = wm.user_id
  where wm.workspace_id = _workspace_id
  order by pg_catalog.lower(coalesce(nullif(pg_catalog.btrim(p.full_name), ''), 'Członek redakcji'));
end;
$function$;

-- Used by the existing full-collection sync to avoid deleting events which
-- already have dependent editorial data. Deletion of such events must be an
-- explicit, separate operation after the user confirms the consequences.
create or replace function public.get_workspace_event_member_directory(
  _workspace_id uuid
)
returns table(member_user_id uuid, display_name text, workspace_role text)
language sql
stable
security invoker
set search_path = ''
as $function$
  select * from private.get_workspace_event_member_directory(_workspace_id);
$function$;

create or replace function public.get_workspace_event_fixture_keys_in_use(
  _workspace_id uuid,
  _fixture_keys text[]
)
returns text[]
language sql
stable
security invoker
set search_path = ''
as $function$
  select coalesce(pg_catalog.array_agg(distinct used.fixture_key), array[]::text[])
  from (
    select a.fixture_key
    from public.workspace_event_assignments a
    where a.workspace_id = _workspace_id and a.fixture_key = any(coalesce(_fixture_keys, array[]::text[]))
    union
    select c.fixture_key
    from public.workspace_event_checklist_items c
    where c.workspace_id = _workspace_id and c.fixture_key = any(coalesce(_fixture_keys, array[]::text[]))
    union
    select t.fixture_key
    from public.workspace_event_tasks t
    where t.workspace_id = _workspace_id and t.fixture_key = any(coalesce(_fixture_keys, array[]::text[]))
    union
    select r.fixture_key
    from public.workspace_event_reports r
    where r.workspace_id = _workspace_id and r.fixture_key = any(coalesce(_fixture_keys, array[]::text[]))
    union
    select s.fixture_key
    from public.workspace_event_accreditation_shares s
    where s.workspace_id = _workspace_id and s.fixture_key = any(coalesce(_fixture_keys, array[]::text[]))
  ) as used
  where (select private.has_workspace_role(_workspace_id, array['owner', 'admin', 'editor']::text[]));
$function$;

-- Public API wrappers. The private implementation functions perform explicit
-- auth.uid() and role checks because SECURITY DEFINER bypasses ordinary RLS.
create or replace function public.initialize_workspace_event_checklist(
  _workspace_id uuid,
  _fixture_key text
)
returns integer
language plpgsql
security invoker
set search_path = ''
as $function$
begin
  return private.initialize_workspace_event_checklist(_workspace_id, _fixture_key);
end;
$function$;

create or replace function public.update_workspace_event_checklist_item(
  _item_id uuid,
  _title text,
  _sort_order integer
)
returns void
language plpgsql
security invoker
set search_path = ''
as $function$
begin
  perform private.update_workspace_event_checklist_item(_item_id, _title, _sort_order);
end;
$function$;

create or replace function public.update_workspace_event_task(
  _task_id uuid,
  _title text,
  _description text,
  _assigned_to uuid,
  _due_at timestamptz,
  _priority text,
  _status text
)
returns void
language plpgsql
security invoker
set search_path = ''
as $function$
begin
  perform private.update_workspace_event_task(
    _task_id, _title, _description, _assigned_to, _due_at, _priority, _status
  );
end;
$function$;

-- ---------------------------------------------------------------------------
-- RLS and grants
-- ---------------------------------------------------------------------------

alter table public.workspace_event_assignments enable row level security;
alter table public.workspace_event_checklist_templates enable row level security;
alter table public.workspace_event_checklist_items enable row level security;
alter table public.workspace_event_tasks enable row level security;
alter table public.workspace_event_reports enable row level security;
alter table public.workspace_event_report_publications enable row level security;
alter table public.workspace_event_accreditation_shares enable row level security;

revoke all on table
  public.workspace_event_assignments,
  public.workspace_event_checklist_templates,
  public.workspace_event_checklist_items,
  public.workspace_event_tasks,
  public.workspace_event_reports,
  public.workspace_event_report_publications,
  public.workspace_event_accreditation_shares
from public, anon, authenticated;

grant select on table
  public.workspace_event_assignments,
  public.workspace_event_checklist_templates,
  public.workspace_event_checklist_items,
  public.workspace_event_tasks,
  public.workspace_event_reports,
  public.workspace_event_report_publications,
  public.workspace_event_accreditation_shares
to authenticated;

grant insert, update, delete on table
  public.workspace_event_assignments,
  public.workspace_event_checklist_templates,
  public.workspace_event_reports,
  public.workspace_event_report_publications
to authenticated;

grant insert, delete on table
  public.workspace_event_checklist_items,
  public.workspace_event_tasks,
  public.workspace_event_accreditation_shares
to authenticated;

grant update (is_completed) on table public.workspace_event_checklist_items to authenticated;
grant update (status) on table public.workspace_event_tasks to authenticated;
grant update (status) on table public.workspace_event_accreditation_shares to authenticated;

grant all on table
  public.workspace_event_assignments,
  public.workspace_event_checklist_templates,
  public.workspace_event_checklist_items,
  public.workspace_event_tasks,
  public.workspace_event_reports,
  public.workspace_event_report_publications,
  public.workspace_event_accreditation_shares
to service_role;

-- Assignments
create policy workspace_event_assignments_member_select
on public.workspace_event_assignments for select to authenticated
using ((select private.is_workspace_member(workspace_id)));

create policy workspace_event_assignments_manager_insert
on public.workspace_event_assignments for insert to authenticated
with check (
  (select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[]))
  and created_by = (select auth.uid())
  and exists (
    select 1 from public.workspace_members wm
    where wm.workspace_id = workspace_event_assignments.workspace_id
      and wm.user_id = workspace_event_assignments.user_id
  )
);

create policy workspace_event_assignments_manager_update
on public.workspace_event_assignments for update to authenticated
using (
  (select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[]))
)
with check (
  (select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[]))
  and exists (
    select 1 from public.workspace_members wm
    where wm.workspace_id = workspace_event_assignments.workspace_id
      and wm.user_id = workspace_event_assignments.user_id
  )
);

create policy workspace_event_assignments_manager_delete
on public.workspace_event_assignments for delete to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])));

-- Checklist templates
create policy workspace_event_checklist_templates_member_select
on public.workspace_event_checklist_templates for select to authenticated
using ((select private.is_workspace_member(workspace_id)));

create policy workspace_event_checklist_templates_manager_insert
on public.workspace_event_checklist_templates for insert to authenticated
with check (
  (select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[]))
  and created_by = (select auth.uid())
);

create policy workspace_event_checklist_templates_manager_update
on public.workspace_event_checklist_templates for update to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])))
with check ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])));

create policy workspace_event_checklist_templates_manager_delete
on public.workspace_event_checklist_templates for delete to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])));

-- Checklist items: all members can toggle is_completed; only managers can
-- insert/delete or use the narrow RPC to edit title/order.
create policy workspace_event_checklist_items_member_select
on public.workspace_event_checklist_items for select to authenticated
using ((select private.is_workspace_member(workspace_id)));

create policy workspace_event_checklist_items_manager_insert
on public.workspace_event_checklist_items for insert to authenticated
with check (
  (select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[]))
  and created_by = (select auth.uid())
  and (
    source_template_id is null
    or exists (
      select 1 from public.workspace_event_checklist_templates t
      where t.id = workspace_event_checklist_items.source_template_id
        and t.workspace_id = workspace_event_checklist_items.workspace_id
    )
  )
);

create policy workspace_event_checklist_items_member_toggle
on public.workspace_event_checklist_items for update to authenticated
using ((select private.is_workspace_member(workspace_id)))
with check ((select private.is_workspace_member(workspace_id)));

create policy workspace_event_checklist_items_manager_delete
on public.workspace_event_checklist_items for delete to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])));

-- Tasks: members may change only status, and only on their own assigned task.
create policy workspace_event_tasks_member_select
on public.workspace_event_tasks for select to authenticated
using ((select private.is_workspace_member(workspace_id)));

create policy workspace_event_tasks_manager_insert
on public.workspace_event_tasks for insert to authenticated
with check (
  (select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[]))
  and created_by = (select auth.uid())
  and (
    assigned_to is null
    or exists (
      select 1 from public.workspace_members wm
      where wm.workspace_id = workspace_event_tasks.workspace_id
        and wm.user_id = workspace_event_tasks.assigned_to
    )
  )
);

create policy workspace_event_tasks_status_update
on public.workspace_event_tasks for update to authenticated
using (
  (select private.is_workspace_member(workspace_id))
  and (
    (select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[]))
    or assigned_to = (select auth.uid())
  )
)
with check (
  (select private.is_workspace_member(workspace_id))
  and (
    (select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[]))
    or assigned_to = (select auth.uid())
  )
);

create policy workspace_event_tasks_manager_delete
on public.workspace_event_tasks for delete to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])));

-- Reports
create policy workspace_event_reports_member_select
on public.workspace_event_reports for select to authenticated
using ((select private.is_workspace_member(workspace_id)));

create policy workspace_event_reports_manager_insert
on public.workspace_event_reports for insert to authenticated
with check (
  (select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[]))
  and created_by = (select auth.uid())
);

create policy workspace_event_reports_manager_update
on public.workspace_event_reports for update to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])))
with check ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])));

create policy workspace_event_reports_manager_delete
on public.workspace_event_reports for delete to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])));

-- Report publications
create policy workspace_event_report_publications_member_select
on public.workspace_event_report_publications for select to authenticated
using ((select private.is_workspace_member(workspace_id)));

create policy workspace_event_report_publications_manager_insert
on public.workspace_event_report_publications for insert to authenticated
with check (
  (select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[]))
  and exists (
    select 1 from public.workspace_event_reports r
    where r.id = workspace_event_report_publications.report_id
      and r.workspace_id = workspace_event_report_publications.workspace_id
  )
);

create policy workspace_event_report_publications_manager_update
on public.workspace_event_report_publications for update to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])))
with check ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])));

create policy workspace_event_report_publications_manager_delete
on public.workspace_event_report_publications for delete to authenticated
using ((select private.has_workspace_role(workspace_id, array['owner','admin','editor']::text[])));

-- Accreditation shares: a row exists only after the user explicitly shares.
create policy workspace_event_accreditation_shares_member_select
on public.workspace_event_accreditation_shares for select to authenticated
using ((select private.is_workspace_member(workspace_id)));

create policy workspace_event_accreditation_shares_owner_insert
on public.workspace_event_accreditation_shares for insert to authenticated
with check (
  user_id = (select auth.uid())
  and (select private.is_workspace_member(workspace_id))
);

create policy workspace_event_accreditation_shares_owner_update
on public.workspace_event_accreditation_shares for update to authenticated
using (
  user_id = (select auth.uid())
  and (select private.is_workspace_member(workspace_id))
)
with check (
  user_id = (select auth.uid())
  and (select private.is_workspace_member(workspace_id))
);

create policy workspace_event_accreditation_shares_owner_delete
on public.workspace_event_accreditation_shares for delete to authenticated
using (
  user_id = (select auth.uid())
  and (select private.is_workspace_member(workspace_id))
);

-- Private functions are callable only by authenticated users; each privileged
-- function independently validates auth.uid() and manager membership.
grant usage on schema private to authenticated;

revoke all on function private.set_event_updated_at() from public, anon, authenticated;
revoke all on function private.set_event_checklist_completion() from public, anon, authenticated;

revoke all on function private.get_workspace_event_member_directory(uuid) from public, anon, authenticated;
grant execute on function private.get_workspace_event_member_directory(uuid) to authenticated;

revoke all on function public.get_workspace_event_member_directory(uuid) from public, anon, authenticated;
grant execute on function public.get_workspace_event_member_directory(uuid) to authenticated;

revoke all on function private.initialize_workspace_event_checklist(uuid, text) from public, anon, authenticated;
grant execute on function private.initialize_workspace_event_checklist(uuid, text) to authenticated;
revoke all on function private.update_workspace_event_checklist_item(uuid, text, integer) from public, anon, authenticated;
grant execute on function private.update_workspace_event_checklist_item(uuid, text, integer) to authenticated;
revoke all on function private.update_workspace_event_task(uuid, text, text, uuid, timestamptz, text, text) from public, anon, authenticated;
grant execute on function private.update_workspace_event_task(uuid, text, text, uuid, timestamptz, text, text) to authenticated;

revoke all on function public.initialize_workspace_event_checklist(uuid, text) from public, anon, authenticated;
grant execute on function public.initialize_workspace_event_checklist(uuid, text) to authenticated;
revoke all on function public.update_workspace_event_checklist_item(uuid, text, integer) from public, anon, authenticated;
grant execute on function public.update_workspace_event_checklist_item(uuid, text, integer) to authenticated;
revoke all on function public.update_workspace_event_task(uuid, text, text, uuid, timestamptz, text, text) from public, anon, authenticated;
grant execute on function public.update_workspace_event_task(uuid, text, text, uuid, timestamptz, text, text) to authenticated;
revoke all on function public.get_workspace_event_fixture_keys_in_use(uuid, text[]) from public, anon, authenticated;
grant execute on function public.get_workspace_event_fixture_keys_in_use(uuid, text[]) to authenticated;



-- Refresh the PostgREST schema cache so the new tables and RPCs are available.
notify pgrst, 'reload schema';
