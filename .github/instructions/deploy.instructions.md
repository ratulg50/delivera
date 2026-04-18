# Deploy Instructions

- Laravel runs on Hostinger VPS using PHP-FPM, Nginx, Supervisor, and PostgreSQL.
- The React admin is deployed as static assets.
- Mobile is delivered through the app distribution channel, not deployed to Hostinger.
- Production object storage and backup uploads use Backblaze B2.
- Local Docker services are limited to PostgreSQL and MinIO for development.
