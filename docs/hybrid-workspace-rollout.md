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

The legacy `public.app_data` row is retained but its API privileges and policies have been removed. This is intentional containment: the old single-row frontend no longer has cloud read/write access. Do not restore broad policies to make the old frontend work.

## Migration constraints

The legacy row `id = 1` contains 66 fixtures, 3 accreditations, 4 links, and a press-card object. Its `user_id` is NULL. No data has been copied or assigned to an account.

## Legacy data migration completed

The owner and destination were confirmed. The source row was copied into the hybrid model:
- Personal profile / press-card metadata: 1 profile.
- Personal accreditations: 3 records.
- SektorZ workspace: 1 workspace; the account is its owner.
- Shared fixtures: 66 records.
- Shared links: 4 records.

The original `public.app_data` row (`id = 1`) remains intact with `user_id IS NULL` as a rollback/reference copy. It has no Data API privileges and no RLS policies, so app users cannot access it through the API. Do not delete it until the new frontend has been deployed and the migrated data has been checked in normal app usage.

Post-migration verification confirmed exact counts and unique legacy record keys. An RLS smoke test confirmed that the owner can read their profile, accreditations and workspace records, while a non-member sees zero rows. This was a SQL-level policy test, not a full browser/two-account integration test.

## Frontend integration still required

The feature branch `index.html` scopes browser-local data by authenticated user and removes calls to the legacy `app_data` API. Cloud synchronization is deliberately paused in this interim version. It is not yet a complete integration with the new tables and must not be merged as the final frontend until refactored to:
- load/save `profiles` and `user_accreditations` by `auth.uid()`;
- resolve the active workspace from `workspace_members`;
- load/save `workspace_fixtures` and `workspace_links` by `workspace_id`;
- upload press-card images to the private Storage bucket;
- show an explicit no-workspace / invitation-required state;
- avoid automatic local-to-cloud overwrite and add conflict-aware sync.

Membership mutations are intentionally closed. Add a secure invite/redeem workflow before enabling team onboarding. The owner must not be able to accidentally promote arbitrary users through direct table writes.

## Verification checklist

- User A cannot read User B's profile or accreditations.
- A non-member cannot read workspace fixtures or links.
- A member with viewer role can read but cannot write shared records.
- Editor can write shared fixtures and links.
- A user cannot change their own workspace role through the client.
- Private Storage objects are not publicly readable and are scoped to the owning user.
- Legacy app_data is inaccessible to anon/authenticated, while the retained row remains available to controlled migration.

## Known follow-up

Enable leaked-password protection in Supabase Auth settings. Keep the public `rls_auto_enable()` function non-executable by app roles; the event trigger remains configured for future DDL.
