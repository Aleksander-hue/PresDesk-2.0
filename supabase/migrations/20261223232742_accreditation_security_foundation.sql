-- Private accreditation history and document storage.
-- Existing accreditation payloads remain in place; only metadata and status history are added.

begin;

-- All current records were audited before this migration: record_key is populated
-- and unique per user. Enforce that invariant for safe relational references.
alter table public.user_accreditations
  alter column record_key set not null;

create table public.user_accreditation_status_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  record_key text not null,
  status text not null check (status in ('pending', 'accepted', 'rejected')),
  changed_at timestamptz not null default now(),
  changed_by uuid,
  constraint user_accreditation_status_history_record_fkey
    foreign key (user_id, record_key)
    references public.user_accreditations (user_id, record_key)
    on delete cascade,
  constraint user_accreditation_status_history_actor_fkey
    foreign key (changed_by) references auth.users (id) on delete set null
);

create index user_accreditation_status_history_record_idx
  on public.user_accreditation_status_history (user_id, record_key, changed_at desc);

alter table public.user_accreditation_status_history enable row level security;

create policy user_accreditation_status_history_owner_select
  on public.user_accreditation_status_history
  for select to authenticated
  using (user_id = (select auth.uid()));

revoke all on public.user_accreditation_status_history from anon, authenticated;
grant select on public.user_accreditation_status_history to authenticated;

create table public.user_accreditation_documents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  record_key text not null,
  storage_path text not null unique,
  file_name text not null check (length(file_name) between 1 and 255),
  mime_type text not null check (mime_type in (
    'application/pdf', 'image/jpeg', 'image/png', 'image/webp'
  )),
  size_bytes bigint not null check (size_bytes between 1 and 10485760),
  created_at timestamptz not null default now(),
  constraint user_accreditation_documents_record_fkey
    foreign key (user_id, record_key)
    references public.user_accreditations (user_id, record_key)
    on delete cascade,
  constraint user_accreditation_documents_path_owner_check
    check (storage_path like user_id::text || '/%')
);

create index user_accreditation_documents_record_idx
  on public.user_accreditation_documents (user_id, record_key, created_at desc);

alter table public.user_accreditation_documents enable row level security;

create policy user_accreditation_documents_owner_select
  on public.user_accreditation_documents
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy user_accreditation_documents_owner_insert
  on public.user_accreditation_documents
  for insert to authenticated
  with check (user_id = (select auth.uid()));

create policy user_accreditation_documents_owner_delete
  on public.user_accreditation_documents
  for delete to authenticated
  using (user_id = (select auth.uid()));

revoke all on public.user_accreditation_documents from anon, authenticated;
grant select, insert, delete on public.user_accreditation_documents to authenticated;

create or replace function private.capture_user_accreditation_status()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  new_status text;
begin
  new_status := new.payload ->> 'status';

  if new_status is null then
    return new;
  end if;

  if new_status not in ('pending', 'accepted', 'rejected') then
    raise exception 'Unsupported accreditation status'
      using errcode = '23514';
  end if;

  if tg_op = 'INSERT' then
    insert into public.user_accreditation_status_history (
      user_id, record_key, status, changed_by
    ) values (
      new.user_id, new.record_key, new_status, auth.uid()
    );
  elsif (old.payload ->> 'status') is distinct from new_status then
    insert into public.user_accreditation_status_history (
      user_id, record_key, status, changed_by
    ) values (
      new.user_id, new.record_key, new_status, auth.uid()
    );
  end if;

  return new;
end;
$$;

revoke all on function private.capture_user_accreditation_status()
  from public, anon, authenticated;

create trigger user_accreditations_capture_status
  after insert or update of payload on public.user_accreditations
  for each row
  execute function private.capture_user_accreditation_status();

insert into public.user_accreditation_status_history (
  user_id, record_key, status, changed_by, changed_at
)
select
  ua.user_id,
  ua.record_key,
  ua.payload ->> 'status',
  null,
  ua.updated_at
from public.user_accreditations ua
where ua.payload ->> 'status' in ('pending', 'accepted', 'rejected')
on conflict do nothing;

insert into storage.buckets (
  id, name, public, file_size_limit, allowed_mime_types
) values (
  'pressdesk-accreditations',
  'pressdesk-accreditations',
  false,
  10485760,
  array['application/pdf', 'image/jpeg', 'image/png', 'image/webp']::text[]
)
on conflict (id) do update
set
  public = false,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

create policy pressdesk_accreditations_owner_select
  on storage.objects
  for select to authenticated
  using (
    bucket_id = 'pressdesk-accreditations'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy pressdesk_accreditations_owner_insert
  on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'pressdesk-accreditations'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy pressdesk_accreditations_owner_update
  on storage.objects
  for update to authenticated
  using (
    bucket_id = 'pressdesk-accreditations'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'pressdesk-accreditations'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy pressdesk_accreditations_owner_delete
  on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'pressdesk-accreditations'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

commit;
