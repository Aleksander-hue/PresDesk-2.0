<div align="center">

# PressDesk

**Editorial workspace for sports photographers and newsroom teams**

[Open the app](https://akopijka.github.io/PresDessk/) · [Documentation](docs/) · [Report a bug](https://github.com/akopijka/PresDessk/issues)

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
│   ├── ARCHITECTURE.md        # Technical architecture
│   ├── FILE-STRUCTURE.md      # File map and ownership
│   ├── PRIVACY-POLICY.md      # Privacy policy draft
│   ├── ROLES-AND-PERMISSIONS.md
│   ├── USER-GUIDE.md
│   └── wiki/                  # Wiki-ready documentation
├── supabase/migrations/       # Database migrations
├── supabase/functions/        # Supabase Edge Functions
├── tests/e2e/                 # Browser tests
├── scripts/                   # Validation scripts
├── .github/
│   ├── CODEOWNERS             # Suggested code owners
│   └── workflows/             # CI workflows
├── CONTRIBUTING.md
└── SECURITY.md
```

## Documentation

- [User guide](docs/USER-GUIDE.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Roles and permissions](docs/ROLES-AND-PERMISSIONS.md)
- [File structure and ownership](docs/FILE-STRUCTURE.md)
- [Privacy policy draft](docs/PRIVACY-POLICY.md)
- [Contributing guide](CONTRIBUTING.md)
- [Security policy](SECURITY.md)
- [Wiki home](docs/wiki/Home.md)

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

See [CODEOWNERS](.github/CODEOWNERS) and [file ownership documentation](docs/FILE-STRUCTURE.md) for review responsibility.
