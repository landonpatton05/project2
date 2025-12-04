#!/usr/bin/env bash
set -e

echo "=== ASE230 Project 2: Docker setup script (setup.sh) ==="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "[1/6] Building Docker images..."
docker compose build

echo "[2/6] Starting containers in the background..."
docker compose up -d

echo "[3/6] Waiting for database to be ready..."
sleep 15

echo "[4/6] Installing Composer dependencies inside app container..."
docker compose exec app composer install --no-interaction --prefer-dist

echo "[5/6] Ensuring APP_KEY is set..."
docker compose exec app php artisan key:generate --force

echo "[6/6] Running database migrations..."
docker compose exec app php artisan migrate --force

echo "=== Dockerized Laravel app is now running at http://127.0.0.1:8000 ==="
echo "To stop it, run: docker compose down"