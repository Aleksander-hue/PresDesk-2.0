# PresDesk — security and privacy notes

Last updated: December 2026.

## Data model
PresDesk uses a mixed personal + newsroom model:
- Personal profile and press-card metadata: `public.profiles`
- Personal accreditation records: `public.user_accreditations`
- Newsroom workspaces and membership: `public.workspaces`, `public.workspace_members`
- Shared fixtures and editorial links: `public.workspace_fixtures`, `public.workspace_links`
- Private press-card images: Storage bucket `pressdesk-private`

Access is enforced by PostgreSQL Row Level Security. Hiding UI controls is not an authorization mechanism.

## Migration status
The legacy `public.app_data` record has been copied into the new model: one personal profile, three personal accreditations, 66 fixtures and four links in the SektorZ workspace. The original legacy row remains intact and unassigned as a rollback/reference copy; its Data API privileges and policies have been removed.

The feature-branch frontend is integrated with the hybrid tables for profile, personal accreditations, shared fixtures and links, and private press-card image storage. The default `main` branch still contains the legacy `app_data` client and is not compatible with the locked legacy table. The feature branch remains under browser-level verification; secure invitations and simultaneous-edit conflict resolution are not yet implemented.

## Credentials
Only the Supabase publishable/anon client key may be used in browser code. Never expose a service-role or secret key in the frontend.

## User rights and contact
For access, correction, export or deletion requests, contact the application administrator through the project's published contact channel.
