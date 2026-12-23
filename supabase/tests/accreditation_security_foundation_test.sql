begin;

select plan(16);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password,
  email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
  created_at, updated_at
) values
  ('00000000-0000-0000-0000-000000000000', '61000000-0000-4000-8000-000000000001',
   'authenticated', 'authenticated', 'accreditation-owner@example.test', '', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('00000000-0000-0000-0000-000000000000', '61000000-0000-4000-8000-000000000002',
   'authenticated', 'authenticated', 'accreditation-outsider@example.test', '', now(), '{}'::jsonb, '{}'::jsonb, now(), now());

insert into public.user_accreditations (user_id, record_key, payload)
values (
  '61000000-0000-4000-8000-000000000001',
  'accreditation-security-test',
  '{"id":"accreditation-security-test","title":"Test accreditation","date":"2026-12-24","status":"pending"}'::jsonb
);

select has_table(
  'public', 'user_accreditation_status_history',
  'status history table exists'
);
select has_table(
  'public', 'user_accreditation_documents',
  'document metadata table exists'
);
select ok(
  (select relrowsecurity from pg_class where oid = 'public.user_accreditation_status_history'::regclass),
  'status history has row level security enabled'
);
select ok(
  (select relrowsecurity from pg_class where oid = 'public.user_accreditation_documents'::regclass),
  'document metadata has row level security enabled'
);
select is(
  (select count(*)::integer from storage.buckets
   where id = 'pressdesk-accreditations' and public = false
     and file_size_limit = 10485760),
  1,
  'accreditation bucket is private and limited to 10 MB'
);
select is(
  (select count(*)::integer from public.user_accreditation_status_history
   where user_id = '61000000-0000-4000-8000-000000000001'
     and record_key = 'accreditation-security-test' and status = 'pending'),
  1,
  'initial status is recorded automatically'
);

set local role anon;
select throws_ok(
  $$select * from public.user_accreditation_status_history$$,
  '42501', null,
  'anonymous users cannot read status history'
);
select throws_ok(
  $$select * from public.user_accreditation_documents$$,
  '42501', null,
  'anonymous users cannot read document metadata'
);

set local role authenticated;
set local request.jwt.claim.sub = '61000000-0000-4000-8000-000000000001';

select is(
  (select count(*)::integer from public.user_accreditation_status_history
   where record_key = 'accreditation-security-test'),
  1,
  'owner can read own status history'
);
select lives_ok(
  $$insert into public.user_accreditation_documents
    (user_id, record_key, storage_path, file_name, mime_type, size_bytes)
    values (
      '61000000-0000-4000-8000-000000000001',
      'accreditation-security-test',
      '61000000-0000-4000-8000-000000000001/accreditation-security-test/document.pdf',
      'document.pdf', 'application/pdf', 1024
    )$$,
  'owner can register own private document metadata'
);
select throws_ok(
  $$insert into public.user_accreditation_status_history
    (user_id, record_key, status)
    values (
      '61000000-0000-4000-8000-000000000001',
      'accreditation-security-test', 'accepted'
    )$$,
  '42501', null,
  'users cannot forge status history entries'
);

update public.user_accreditations
set payload = jsonb_set(payload, '{status}', '"accepted"'::jsonb)
where user_id = '61000000-0000-4000-8000-000000000001'
  and record_key = 'accreditation-security-test';

select is(
  (select count(*)::integer from public.user_accreditation_status_history
   where record_key = 'accreditation-security-test'),
  2,
  'status change appends a second history entry'
);
select is(
  (select status from public.user_accreditation_status_history
   where record_key = 'accreditation-security-test' and status = 'accepted'
   order by changed_at desc, id desc limit 1),
  'accepted',
  'history stores the new status'
);
select is(
  (select count(*)::integer from public.user_accreditation_documents
   where record_key = 'accreditation-security-test'),
  1,
  'owner can read own document metadata'
);

set local request.jwt.claim.sub = '61000000-0000-4000-8000-000000000002';
select is(
  (select count(*)::integer from public.user_accreditation_status_history
   where record_key = 'accreditation-security-test'),
  0,
  'another user cannot read private status history'
);
select is(
  (select count(*)::integer from public.user_accreditation_documents
   where record_key = 'accreditation-security-test'),
  0,
  'another user cannot read private document metadata'
);

rollback;
