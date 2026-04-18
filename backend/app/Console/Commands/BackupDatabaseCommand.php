<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\Process\Process;

class BackupDatabaseCommand extends Command
{
    protected $signature = 'app:backup-database';

    protected $description = 'Create a PostgreSQL backup and store it on the configured disk';

    public function handle(): int
    {
        if (config('database.default') !== 'pgsql') {
            $this->warn('Skipping backup because the default connection is not PostgreSQL.');

            return self::SUCCESS;
        }

        $fileName = now()->format('Ymd_His') . '_delivera.sql';
        $tempPath = storage_path('app/' . $fileName);
        $process = new Process([
            'pg_dump',
            '--host=' . (string) config('database.connections.pgsql.host'),
            '--port=' . (string) config('database.connections.pgsql.port'),
            '--username=' . (string) config('database.connections.pgsql.username'),
            '--dbname=' . (string) config('database.connections.pgsql.database'),
            '--file=' . $tempPath,
            '--no-password',
        ], base_path(), [
            'PGPASSWORD' => (string) config('database.connections.pgsql.password'),
        ]);

        $process->run();

        if (! $process->isSuccessful()) {
            Log::error('Database backup failed.', ['output' => $process->getErrorOutput()]);
            $this->error('Database backup failed.');

            return self::FAILURE;
        }

        $disk = (string) env('BACKUP_DISK', 's3');
        $path = trim((string) env('BACKUP_PATH', 'backups'), '/') . '/' . $fileName;
        Storage::disk($disk)->put($path, file_get_contents($tempPath));
        @unlink($tempPath);

        $this->info('Backup stored at ' . $path);

        return self::SUCCESS;
    }
}
