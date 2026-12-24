<div align="center">

# PressDesk

**Editorial workspace for sports photographers and newsroom teams**

[Open the app](https://akopijka.github.io/PresDessk/) · [Documentation](docs/) · [Wiki](https://github.com/akopijka/PresDessk/wiki) · [Discussions](https://github.com/akopijka/PresDessk/discussions) · [Report a bug](https://github.com/akopijka/PresDessk/issues)

A bilingual (Polish / English) newsroom workspace for managing press credentials, accreditations, fixtures and editorial resources.

</div>

---

## Overview

PressDesk brings personal press information and shared newsroom operations into one lightweight web application. It is designed for sports photographers, reporters and editorial teams who need a clear place to organise event coverage.

## Features

- **Overview** — a quick summary of newsroom activity.
- **Press card** — personal profile and press-card image.
- **Accreditations** — personal accreditation requests and statuses.
- **Fixtures** — a shared calendar of matches and events.
- **Event Center** — assignments, checklists, tasks, reports and publication links for event coverage.
- **Editorial links** — shared links to useful newsroom services.
- **Team workspace** — member roles and invitations, subject to backend permissions.
- **Appearance** — responsive Editorial interface with light and dark themes.
- **Languages** — Polish and English interface.
- **Data sync** — Supabase authentication, PostgreSQL and Row Level Security.

## Screens and access model

PressDesk uses a hybrid personal + workspace model:

| Personal data | Shared workspace data |
|---|---|
| Profile and press card | Fixtures and event calendar |
| Accreditation requests | Editorial links |
| Personal account | Workspace membership and roles |

Workspace access is controlled by backend policies. The interface alone is never treated as an authorization boundary.

## Technology

| Layer | Technology |
|---|---|
| Frontend | HTML5, vanilla JavaScript |
| Styling | Tailwind CSS CDN + project CSS |
| Authentication | Supabase Auth |
| Database | Supabase PostgreSQL + RLS |
| File storage | Supabase Storage |
| Server-side workflows | Supabase Edge Functions |
| Hosting | GitHub Pages |
| Quality checks | GitHub Actions + Playwright |

## Getting started

The application is hosted at:

**https://akopijka.github.io/PresDessk/**

1. Open the application.
2. Sign in or create an account.
3. Use the navigation to open the relevant workspace section.
4. Ask a workspace owner/admin for an invitation if you need access to a newsroom workspace.

For local development, serve the repository root with a static HTTP server. Do not open the app as a `file://` URL because browser authentication and module loading may behave differently.

## Repository map

```text
.
├── index.html                 # Main application
├── assets/
│   ├── css/pressdesk.css      # Design system and application styles
│   └── js/theme.js            # Theme preferences
├── docs/
│   ├── architecture.md        # Technical architecture
│   ├── event-center-database-design.md # Event workflow and data model
│   ├── file-structure.md      # File map and ownership
│   ├── privacy-policy.md      # Privacy policy draft
│   ├── roles-and-permissions.md
│   ├── user-guide.md
│   └── wiki/                  # Wiki-ready documentation
├── supabase/migrations/       # Database migrations
├── supabase/functions/        # Supabase Edge Functions
├── tests/e2e/                 # Browser tests
├── scripts/                   # Validation scripts
├── .github/
│   ├── CODEOWNERS             # Suggested code owners
│   ├── ISSUE_TEMPLATE/        # Bug and feature forms
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/             # CI workflows
├── CONTRIBUTING.md
├── CODE_OF_CONDUCT.md
├── SECURITY.md
└── SUPPORT.md
```

## Documentation

- [User guide](docs/user-guide.md)
- [Event Center database design](docs/event-center-database-design.md)
- [Architecture](docs/architecture.md)
- [Roles and permissions](docs/roles-and-permissions.md)
- [File structure and ownership](docs/file-structure.md)
- [Privacy policy draft](docs/privacy-policy.md)
- [Contributing guide](CONTRIBUTING.md)
- [Security policy](SECURITY.md)
- [Wiki home](https://github.com/akopijka/PresDessk/wiki)
- [Support](SUPPORT.md)
- [Code of conduct](CODE_OF_CONDUCT.md)

> The privacy policy is a draft and must be completed with the data controller's details, legal bases and retention periods before being presented as the final legal notice.

## Development and quality

Pull Requests are validated with GitHub Actions. The project includes inline JavaScript validation and Playwright browser tests.

The repository's CI status is the source of truth for each commit. A successful Pages build does not by itself prove that authentication, email invitations or all role-based flows work end to end.

## Current limitations

- Simultaneous edits may use last-write-wins synchronisation; conflict resolution is not yet a full revision-history system.
- Invitation delivery and redemption should be verified end to end with separate test accounts.
- Supabase Preview migration history must remain aligned with the SQL migration files in this repository.
- Production readiness should be assessed against the latest CI runs and a manual role-based test plan.

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a Pull Request. Use a feature branch, explain the change, and include relevant test results.

## Security

Never commit Supabase service-role keys, private tokens, passwords, user exports or real accreditation documents. See [SECURITY.md](SECURITY.md) for reporting instructions.

## Maintainer

Repository owner: [@akopijka](https://github.com/akopijka)

See [CODEOWNERS](.github/CODEOWNERS) and [file ownership documentation](docs/file-structure.md) for review responsibility.
