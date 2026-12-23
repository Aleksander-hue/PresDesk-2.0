# PresDesk 2.0

PresDesk is a web application for sports photographers and editorial teams.

## Features
- Personal press card and profile
- Personal accreditation requests and statuses
- Shared newsroom fixtures and event calendar
- Shared editorial links
- Supabase authentication and row-level access control
- Private press-card image storage
- JSON backup and restore

## Technology
- HTML5, Tailwind CSS, vanilla JavaScript
- Supabase Auth, PostgreSQL, Row Level Security and Storage
- GitHub Pages

## Architecture
PresDesk uses a hybrid personal + newsroom model. Personal profiles, press cards and accreditations are private to each user. Fixtures and editorial links belong to a newsroom workspace and are available only to its members.

## Release status
The hybrid frontend and database foundation have been merged into `main` (PR #1). The inline JavaScript validation workflow passes on the merge commit.

The release is **merged, but not yet fully production-verified**. Remaining work:
- Browser-level tests with two accounts and all workspace roles.
- Secure workspace invitation and redemption flow.
- Conflict detection/resolution for simultaneous edits (current sync is last-write-wins).
- Enable leaked-password protection in Supabase Auth.
- Verify the live GitHub Pages deployment and end-to-end login, sync and image upload.

See [the hybrid workspace rollout guide](docs/hybrid-workspace-rollout.md) for the detailed verification checklist and known limitations.
