# Backend Instructions

- Laravel API code lives in `backend/`.
- JWT auth, RBAC, analytics, upload flows, and scheduled backups are critical paths.
- Production storage is Backblaze B2 through Laravel's `s3` disk.
- Local development may use MinIO, but docs and defaults should keep B2 as the production target.

## Verify

- `composer test`
- `php artisan route:list`
- `npm run build` when backend assets change
