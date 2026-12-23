# PressDesk — hybrid workspace rollout

## Data model

- `profiles`: private profile and press-card metadata, keyed by `auth.users.id`.
- `user_accreditations`: private accreditation records, owned by one user.
- `workspaces`: newsroom/workspace metadata.
- `workspace_members`: workspace membership and role (`owner`, `admin`, `editor`, `photographer`, `viewer`).
- `workspace_fixtures`: shared fixture/event records.
- `workspace_links`: shared newsroom links.
- Storage bucket `pressdesk-private`: private press-card images, stored under `<auth.uid()>/...`.

Authorization is enforced by RLS. Frontend visibility is not an authorization boundary.

## Applied foundation

The database foundation is applied to Supabase project `mrsawjhmteidabkdrtpc`:
- `20261223184845_create_pressdesk_hybrid_foundation`
- `20261223184912_harden_legacy_data_and_workspace_permissions`
- `20261223185840_add_stable_record_keys_for_pressdesk_sync`
- `20261223190100_fix_workspace_bootstrap_membership_policy`
- `20261223190200_make_workspace_creation_safe_for_authenticated_users`
- `20261223190400_move_workspace_bootstrap_definer_to_private_schema`

The legacy `public.app_data` row is retained but its API privileges and policies have been removed. This is intentional containment: the old single-row frontend no longer has cloud read/write access. Do not restore broad policies to make the old frontend work.

## Migration constraints

The legacy row `id = 1` originally contained 66 fixtures, 3 accreditations, 4 links, and press-card metadata. Its `user_id` remains NULL. The row is retained as a rollback/reference copy and is not exposed to application roles.

## Legacy data migration completed

The owner and destination were confirmed. The source row was copied into the hybrid model:
- Personal profile / press-card metadata: 1 profile.
- Personal accreditations: 3 records.
- SektorZ workspace: 1 workspace; the account is its owner.
- Shared fixtures: 66 records.
- Shared links: 4 records.

The original `public.app_data` row (`id = 1`) remains intact with `user_id IS NULL` as a rollback/reference copy. It has no Data API privileges and no RLS policies, so app users cannot access it through the API. Do not delete it until the new frontend has been deployed and the migrated data has been checked in normal app usage.

Post-migration verification confirmed exact counts and unique legacy record keys. An RLS smoke test confirmed that the owner can read their profile, accreditations and workspace records, while a non-member sees zero rows. This was a SQL-level policy test, not a full browser/two-account integration test.

## Frontend integration status

The hybrid frontend is merged into the default `main` branch (PR #1). The current `main/index.html` connects the application to the hybrid schema to the hybrid schema:
- reads the signed-in user's `profiles` and `user_accreditations`;
- resolves memberships and the active workspace, with a selector when multiple workspaces are available;
- reads/writes shared fixtures and links using stable logical keys and per-record upserts/deletes;
- uploads press-card images to the private `pressdesk-private` bucket and loads them using signed URLs;
- keeps browser-local data scoped by authenticated user and falls back to it when cloud loading fails;
- validates imported and edited links to allow only `http:` and `https:`;
- blocks shared fixture/link editing for roles without write permission.

The stable-key migration adds generated `record_key` columns and unique indexes for accreditations, fixtures and links. Workspace creation is exposed through a `SECURITY INVOKER` public RPC wrapper that calls a narrowly scoped `SECURITY DEFINER` function in the non-exposed `private` schema. The definer function checks `auth.uid()`, uses a fixed empty search path, validates the workspace name, accepts no caller-supplied user ID, and is executable only by `authenticated`. A transactional SQL smoke test successfully created and rolled back a temporary workspace under the `authenticated` role. Supabase security checks no longer report an exposed authenticated `SECURITY DEFINER` function. Current database counts remain 3 personal accreditations, 66 shared fixtures and 4 shared links; all logical keys are unique.

The merge is complete, but production readiness is not fully verified. The app still needs full browser-level testing with at least two accounts and each workspace role. Secure invitation/redeem flow is not implemented; membership writes remain closed. Conflict resolution for simultaneous edits is not yet implemented (cloud writes are last-write-wins). Do not treat the merge or syntax check as proof of end-to-end production readiness.

## Release verification status

- Merged to `main` by squash merge in PR #1.
- GitHub Actions inline-JavaScript validation passed on the merge commit.
- `main/index.html` was checked after merge and contains no references to legacy `app_data`.
- SQL-level RLS, workspace creation and upsert smoke tests passed before merge.
- Browser/two-account tests, live GitHub Pages deployment verification and end-to-end upload/login tests are still outstanding.

## Verification checklist

- User A cannot read User B's profile or accreditations.
- A non-member cannot read workspace fixtures or links.
- A member with viewer role can read but cannot write shared records.
- Editor can write shared fixtures and links.
- A user cannot change their own workspace role through the client.
- Private Storage objects are not publicly readable and are scoped to the owning user.
- Legacy app_data is inaccessible to anon/authenticated, while the retained row remains available to controlled migration.

## Known follow-up

Enable leaked-password protection in Supabase Auth settings (current Supabase security warning). Keep the public `rls_auto_enable()` function non-executable by app roles; the event trigger remains configured for future DDL.
