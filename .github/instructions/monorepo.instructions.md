# Delivera Monorepo Instructions

## Architecture decisions

- One repository contains three deliverables: Laravel API, React admin, Flutter mobile.
- CI is split by app path, not by separate repositories.
- Env files and deployment targets stay separate per app.
- Shared docs and issue tracking stay at the repository root.

## Change discipline

- Update docs when deploy steps, storage providers, or environment variables change.
- Prefer local app verification over repo-wide commands.
- Avoid editing multiple apps unless the feature genuinely spans them.
