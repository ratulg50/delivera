# Hostinger VPS Deployment

## Production approach

Use Docker locally for infrastructure dependencies, but keep production simple on Hostinger VPS:

- Run Laravel with PHP-FPM and Nginx directly on the VPS.
- Host the React admin as static files behind Nginx.
- Use PostgreSQL directly on the VPS or a managed PostgreSQL instance.
- Use Backblaze B2 through Laravel's `s3` disk for production object storage and backup uploads.

## Monorepo deployment model

Delivera stays in a single repository, but each app deploys independently:

- `backend/` deploys to Hostinger VPS.
- `admin/` builds separately and deploys as static assets.
- `mobile/` is packaged and distributed separately from VPS deployment.
- `.github/` and `docs/` stay shared at repo level.

## Server packages

Install:

- PHP 8.2+
- Composer
- Nginx
- PostgreSQL client tools including `pg_dump`
- Node.js 20+
- Supervisor
- Certbot
- UFW

## Laravel deploy flow

1. Upload or clone the repository.
2. Set `backend/.env` for PostgreSQL, JWT, queue, and Backblaze B2 storage.
3. Run `composer install --no-dev --optimize-autoloader`.
4. Run `php artisan key:generate` if needed.
5. Run `php artisan migrate --force`.
6. Run `php artisan optimize`.
7. Configure Supervisor for `php artisan queue:work --tries=3 --timeout=90`.
8. Add a cron entry for Laravel scheduler: `* * * * * php /path/to/backend/artisan schedule:run >> /dev/null 2>&1`.
9. Confirm `BACKUP_DISK=s3` so scheduled PostgreSQL dumps are uploaded to Backblaze B2.

## React admin deploy flow

1. Run `npm ci` in `admin/`.
2. Run `npm run build`.
3. Copy `admin/dist` into an Nginx web root.
4. Configure SPA fallback to `index.html`.

## Mobile release flow

1. Run `flutter pub get` in `mobile/`.
2. Build per target platform.
3. Distribute through your chosen mobile release channel.

## HTTPS and firewall

1. Point your domain to the VPS.
2. Use Certbot with Nginx.
3. Allow `OpenSSH`, `Nginx Full`, and PostgreSQL only if remote DB access is required.

## Reliability checklist

- Configure `APP_DEBUG=false`.
- Send Laravel logs to rotating files.
- Keep queue workers under Supervisor with `autorestart=true`.
- Verify `app:backup-database` runs daily through the scheduler and uploads to Backblaze B2.
- Monitor `storage/logs/laravel.log` and Nginx access/error logs.
- Set API and upstream timeout values in Nginx for image uploads.

## Backblaze B2 example

```env
AWS_ACCESS_KEY_ID=...
AWS_SECRET_ACCESS_KEY=...
AWS_DEFAULT_REGION=us-east-005
AWS_BUCKET=delivera
AWS_ENDPOINT=https://s3.us-east-005.backblazeb2.com
AWS_URL=https://f000.backblazeb2.com/file/delivera
AWS_USE_PATH_STYLE_ENDPOINT=true
BACKUP_DISK=s3
BACKUP_PATH=backups
```
