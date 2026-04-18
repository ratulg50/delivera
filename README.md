# Delivera

Monorepo for the confirmed delivery-system architecture:

- `backend/` Laravel API for JWT auth, role-aware order flows, analytics, Backblaze B2 uploads, and scheduled PostgreSQL backups.
- `admin/` React admin dashboard with analytics charts, order monitoring, user management, and location preview.
- `mobile/` Flutter app scaffold for sales and delivery flows with offline-first retry support.
- `docs/` shared deployment and operating documentation.
- `.github/` monorepo governance, path-based CI workflows, and AI orchestration instructions.
- `docker-compose.yml` local infrastructure for PostgreSQL and MinIO.

## Monorepo operating model

Delivera stays in one repository, with separate pipelines, environment files, and deployment targets per app.

- `backend/` deploys to Hostinger VPS.
- `admin/` deploys as static assets.
- `mobile/` builds independently for app distribution.
- `docs/` and `.github/` stay shared at repo level.

Each app has its own GitHub Actions workflow under `.github/workflows/`.

## Local infrastructure

Use Docker locally for the services that are simplest to containerize and should behave like production dependencies:

```bash
docker compose up -d
```

This starts:

- PostgreSQL on `localhost:5432`
- MinIO on `localhost:9000`
- MinIO console on `localhost:9001`

MinIO is for local development only. Production object storage and scheduled backup uploads use Backblaze B2.

Recommended backend storage variables for local MinIO development:

```env
FILESYSTEM_DISK=s3
AWS_ACCESS_KEY_ID=minioadmin
AWS_SECRET_ACCESS_KEY=minioadmin
AWS_DEFAULT_REGION=auto
AWS_BUCKET=delivera
AWS_ENDPOINT=http://127.0.0.1:9000
AWS_URL=http://127.0.0.1:9000/delivera
AWS_USE_PATH_STYLE_ENDPOINT=true
BACKUP_DISK=local
```

Recommended backend storage variables for production Backblaze B2:

```env
FILESYSTEM_DISK=s3
AWS_ACCESS_KEY_ID=your-b2-key-id
AWS_SECRET_ACCESS_KEY=your-b2-application-key
AWS_DEFAULT_REGION=us-east-005
AWS_BUCKET=delivera
AWS_ENDPOINT=https://s3.us-east-005.backblazeb2.com
AWS_URL=https://f000.backblazeb2.com/file/delivera
AWS_USE_PATH_STYLE_ENDPOINT=true
BACKUP_DISK=s3
BACKUP_PATH=backups
```

## Backend

```bash
cd backend
composer install
copy .env.example .env
php artisan key:generate
php artisan migrate --seed
php artisan serve
```

JWT uses `JWT_SECRET` when set, otherwise falls back to `APP_KEY`.

Backend CI is path-scoped in `.github/workflows/backend-ci.yml`.

## Admin

```bash
cd admin
npm install
npm run dev
```

Set `VITE_API_BASE_URL=http://localhost:8000/api/v1` for the live API.

Admin CI is path-scoped in `.github/workflows/admin-ci.yml`.

## Mobile

Install Flutter locally first, then:

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

The Android emulator should hit the host machine via `10.0.2.2`.

Mobile CI is path-scoped in `.github/workflows/mobile-ci.yml`.
