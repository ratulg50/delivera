# Delivera Multi-Agent Guide

Use the orchestrator when a task may touch multiple apps or deployment docs.

## Recommended routing

- Backend-only task: route to `backend-engineer`.
- Admin-only task: route to `frontend-admin-engineer`.
- Mobile-only task: route to `mobile-engineer`.
- Deployment, CI, `.github`, Hostinger, or Backblaze B2 task: route to `release-engineer`.
- Cross-app feature or API contract change: start with `orchestrator`.

## Monorepo rules

1. Do not duplicate business rules across apps without checking the backend source of truth.
2. If a backend response shape changes, update the admin and mobile consumers or explicitly document why not.
3. Treat `.github` and `docs/` as first-class parts of the repo. CI and deployment docs are part of the product.
