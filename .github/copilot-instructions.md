# Delivera Monorepo Copilot Instructions

## Repository shape

- `backend/` contains the Laravel API and operational backend code.
- `admin/` contains the React admin panel.
- `mobile/` contains the Flutter mobile client.
- `docs/` contains deployment and operating documentation.
- `.github/` contains repo governance, CI workflows, prompts, and agent instructions.

## Working rules

1. Keep Delivera as a single monorepo. Do not split features across repos.
2. Prefer changes scoped to one app unless the feature genuinely crosses boundaries.
3. When API contracts change in `backend/`, review `admin/`, `mobile/`, and `docs/` in the same task.
4. Local development storage uses MinIO only. Production object storage and scheduled database backup uploads use Backblaze B2.
5. Keep production guidance aligned to Hostinger VPS for Laravel and static hosting for the admin app.
6. Do not reintroduce Cloudflare R2 or generic multi-provider wording unless the repository requirements change.

## Verification by app

- Backend: `composer test`, `php artisan route:list`, and `npm run build` inside `backend/` when assets or Vite config change.
- Admin: `npm run lint` and `npm run build` inside `admin/`.
- Mobile: `flutter analyze` and `flutter test` inside `mobile/`.
- Docs and `.github`: verify impacted workflows, instructions, and deployment steps are consistent with the implemented code.

## CI intent

- `backend-ci.yml` runs only for backend-related paths.
- `admin-ci.yml` runs only for admin-related paths.
- `mobile-ci.yml` runs only for mobile-related paths.
- `security-scan.yml` is repo-wide.

## Environment boundaries

- Keep env files app-local. Do not mix backend secrets into admin or mobile docs.
- Backend production storage uses the Laravel `s3` disk configured for Backblaze B2.
- Backup uploads should target the same cloud storage layer unless explicitly changed.
