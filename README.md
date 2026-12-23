# PresDesk 2.0

PresDesk is a web application for sports photographers and editorial teams.

## Features
- Personal press card and profile
- Personal accreditation requests and statuses
- Shared newsroom fixtures and event calendar
- Shared editorial links
- Supabase authentication and row-level access control
- JSON backup and restore

## Technology
- HTML5, Tailwind CSS, vanilla JavaScript
- Supabase Auth, PostgreSQL, Row Level Security and Storage
- GitHub Pages

## Architecture
PresDesk is moving to a mixed personal + newsroom model. Personal profiles, press cards and accreditations are private to each user. Fixtures and editorial links belong to a newsroom workspace and are available only to its members.

See [the hybrid workspace rollout guide](docs/hybrid-workspace-rollout.md) for the current migration state and remaining frontend work.

**Status:** Under active development. Do not treat the current main-branch frontend as compatible with the new database model until the frontend migration is completed.
