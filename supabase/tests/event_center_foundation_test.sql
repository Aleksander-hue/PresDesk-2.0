begin;

select plan(21);

-- Deterministic identities; all setup is rolled back at the end.
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password,
  email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
  created_at, updated_at
) values
  ('00000000-0000-0000-0000-000000000000', '10000000-0000-4000-8000-000000000001',
   'authenticated', 'authenticated', 'event-owner@example.test', '', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('00000000-0000-0000-0000-000000000000', '10000000-0000-4000-8000-000000000002',
   'authenticated', 'authenticated', 'event-member@example.test', '', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('00000000-0000-0000-0000-000000000000', '10000000-0000-4000-8000-000000000003',
   'authenticated', 'authenticated', 'event-outsider@example.test', '', now(), '{}'::jsonb, '{}'::jsonb, now(), now());

insert into public.workspaces (id, name, created_by)
values ('20000000-0000-4000-8000-000000000001', 'Event Center Test', '10000000-0000-4000-8000-000000000001');

insert into public.workspace_members (workspace_id, user_id, role)
values
  ('20000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', 'owner'),
  ('20000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000002', 'photographer');

insert into public.profiles (id, full_name, editorial, card_number)
values
  ('10000000-0000-4000-8000-000000000001', 'Owner Editor', 'SektorZ', 'PRIVATE-OWNER-CARD'),
  ('10000000-0000-4000-8000-000000000002', 'Member Photographer', 'SektorZ', 'PRIVATE-MEMBER-CARD'),
  ('10000000-0000-4000-8000-000000000003', 'Outside User', 'SektorZ', 'PRIVATE-OUTSIDER-CARD');

insert into public.workspace_fixtures (workspace_id, payload, created_by)
values
  ('20000000-0000-4000-8000-000000000001', '{"id":"event-center-test-1","title":"Test event one","date":"2026-12-23"}'::jsonb, '10000000-0000-4000-8000-000000000001'),
  ('20000000-0000-4000-8000-000000000001', '{"id":"event-center-test-2","title":"Test event two","date":"2026-12-24"}'::jsonb, '10000000-0000-4000-8000-000000000001');

insert into public.workspace_event_tasks (
  id, workspace_id, fixture_key, title, assigned_to, created_by
) values
  ('30000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001',
   'event-center-test-1', 'Member task', '10000000-0000-4000-8000-000000000002',
   '10000000-0000-4000-8000-000000000001'),
  ('30000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000001',
   'event-center-test-1', 'Owner task', '10000000-0000-4000-8000-000000000001',
   '10000000-0000-4000-8000-000000000001');

insert into public.workspace_event_checklist_items (
  id, workspace_id, fixture_key, title, created_by
) values (
  '40000000-0000-4000-8000-000000000001',
  '20000000-0000-4000-8000-000000000001',
  'event-center-test-1',
  'Check accreditation requirements',
  '10000000-0000-4000-8000-000000000001'
);

insert into public.workspace_event_accreditation_shares (
  id, workspace_id, fixture_key, user_id, status
) values (
  '50000000-0000-4000-8000-000000000001',
  '20000000-0000-4000-8000-000000000001',
  'event-center-test-1',
  '10000000-0000-4000-8000-000000000002',
  'pending'
);

-- Unauthenticated requests have no grants, so they fail before RLS.
set local role anon;
select throws_ok(
  $$select * from public.workspace_event_tasks$$,
  '42501', null,
  'anon cannot read event tasks'
);
select throws_ok(
  $$insert into public.workspace_event_tasks (workspace_id, fixture_key, title)
    values ('20000000-0000-4000-8000-000000000001', 'event-center-test-1', 'anon task')$$,
  '42501', null,
  'anon cannot insert event tasks'
);

-- A workspace member sees workspace tasks and can update only their own status.
set local role authenticated;
set local request.jwt.claim.sub = '10000000-0000-4000-8000-000000000002';

select is(
  (select count(*)::integer from public.workspace_event_tasks),
  2,
  'member can read tasks in their workspace'
);

select results_eq(
  $$select display_name from public.get_workspace_event_member_directory(
      '20000000-0000-4000-8000-000000000001'
    ) order by display_name$$,
  array['Member Photographer', 'Owner Editor']::text[],
  'member directory exposes only workspace member display names'
);

select is_empty(
  $$select card_number from public.profiles
      where id = '10000000-0000-4000-8000-000000000001'$$,
  'member cannot read another members private press card number'
);

select results_eq(
  $$update public.workspace_event_tasks
      set status = 'in_progress'
      where id = '30000000-0000-4000-8000-000000000001'
      returning status$$,
  array['in_progress']::text[],
  'member can update the status of their assigned task'
);

select throws_ok(
  $$update public.workspace_event_tasks
      set title = 'tampered title'
      where id = '30000000-0000-4000-8000-000000000001'$$,
  '42501', null,
  'member cannot update task title directly'
);

select is_empty(
  $$update public.workspace_event_tasks
      set status = 'done'
      where id = '30000000-0000-4000-8000-000000000002'
      returning status$$,
  'member cannot update another users task status'
);

select results_eq(
  $$update public.workspace_event_checklist_items
      set is_completed = true
      where id = '40000000-0000-4000-8000-000000000001'
      returning completed_by::text$$,
  array['10000000-0000-4000-8000-000000000002']::text[],
  'member can complete checklist item and metadata records the actor'
);

select throws_ok(
  $$update public.workspace_event_checklist_items
      set title = 'tampered checklist title'
      where id = '40000000-0000-4000-8000-000000000001'$$,
  '42501', null,
  'member cannot change checklist structure directly'
);

select results_eq(
  $$select status from public.workspace_event_accreditation_shares
      where id = '50000000-0000-4000-8000-000000000001'$$,
  array['pending']::text[],
  'workspace member sees only the voluntarily shared accreditation status'
);

select results_eq(
  $$update public.workspace_event_accreditation_shares
      set status = 'accepted'
      where id = '50000000-0000-4000-8000-000000000001'
      returning status$$,
  array['accepted']::text[],
  'user can update their own shared accreditation status'
);

select throws_ok(
  $$select public.update_workspace_event_task(
      '30000000-0000-4000-8000-000000000001',
      'Not allowed', null,
      '10000000-0000-4000-8000-000000000002',
      null, 'normal', 'todo'
  )$$,
  '42501', null,
  'non-manager cannot use manager task update function'
);

-- A workspace owner can use the narrowly scoped manager functions.
set local request.jwt.claim.sub = '10000000-0000-4000-8000-000000000001';

select lives_ok(
  $$select public.update_workspace_event_task(
      '30000000-0000-4000-8000-000000000001',
      'Updated by owner', 'Manager update', 
      '10000000-0000-4000-8000-000000000002',
      null, 'high', 'todo'
  )$$,
  'manager can update task through validated RPC'
);

select results_eq(
  $$select title from public.workspace_event_tasks
      where id = '30000000-0000-4000-8000-000000000001'$$,
  array['Updated by owner']::text[],
  'manager task RPC changes the intended task'
);

select is(
  public.initialize_workspace_event_checklist(
    '20000000-0000-4000-8000-000000000001',
    'event-center-test-2'
  ),
  5,
  'first checklist initialization creates the standard five items'
);

select is(
  public.initialize_workspace_event_checklist(
    '20000000-0000-4000-8000-000000000001',
    'event-center-test-2'
  ),
  0,
  'repeated checklist initialization does not duplicate items'
);

select ok(
  'event-center-test-1' = any(
    public.get_workspace_event_fixture_keys_in_use(
      '20000000-0000-4000-8000-000000000001',
      array['event-center-test-1', 'event-center-test-2']::text[]
    )
  ),
  'sync protection returns event keys which have dependent editorial data'
);

-- A non-member sees no workspace data, including shared accreditation status.
set local request.jwt.claim.sub = '10000000-0000-4000-8000-000000000003';

select is_empty(
  $$select * from public.workspace_event_tasks$$,
  'non-member cannot read workspace tasks'
);

select is_empty(
  $$select * from public.workspace_event_accreditation_shares$$,
  'non-member cannot read shared accreditation status'
);

select throws_ok(
  $$select * from public.get_workspace_event_member_directory(
      '20000000-0000-4000-8000-000000000001'
  )$$,
  '42501', null,
  'non-member cannot access workspace member directory'
);

select * from finish();
rollback;
