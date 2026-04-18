# Delivera Review Instructions

Focus code review on correctness and operational risk.

## Primary review checks

1. API changes in `backend/` must preserve role gating, validation, idempotency, and upload behavior.
2. Production storage and backup changes must remain Backblaze B2 oriented, with MinIO limited to local development.
3. Workflow changes must preserve app isolation. A change under `admin/` should not force backend or mobile CI unless a shared file truly requires it.
4. Deployment documentation must stay consistent with Hostinger VPS for the backend and static deployment for the admin app.
5. Mobile changes should preserve offline queue semantics and retry-safe behavior.

## Review output style

- Findings first, ordered by severity.
- Cite concrete files and lines when possible.
- Mention testing gaps if a workflow or verification step is missing.
