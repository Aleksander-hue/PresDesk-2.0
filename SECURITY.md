# PresDesk — security and privacy notes

Last updated: December 2026.

## Data model
PresDesk is transitioning from a single shared `public.app_data` JSON record to a mixed model:
- Personal profile and press-card metadata: `public.profiles`
- Personal accreditation records: `public.user_accreditations`
- Newsroom workspaces and membership: `public.workspaces`, `public.workspace_members`
- Shared fixtures and editorial links: `public.workspace_fixtures`, `public.workspace_links`
- Private press-card images: Storage bucket `pressdesk-private`

Access is enforced by PostgreSQL Row Level Security. Hiding UI controls is not an authorization mechanism.

## Migration status
The legacy `public.app_data` record is retained for controlled migration, but its API privileges and policies have been removed. The existing main-branch frontend still uses `app_data(id = 1)` and is not compatible with this secured schema yet. Until the frontend migration is complete, cloud synchronization through the old frontend is unavailable; local browser data remains separate and should be exported before changing browsers or devices.

The legacy record has no owner assigned. Do not copy its contents into a personal profile or workspace until the data owner and newsroom destination have been explicitly confirmed.

## Credentials
Only the Supabase publishable/anon client key may be used in browser code. Never expose a service-role or secret key in the frontend.

## User rights and contact
For access, correction, export or deletion requests, contact the application administrator through the project's published contact channel.
