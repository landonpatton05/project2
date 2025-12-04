#!/usr/bin/env bash
set -e

echo "=== ASE230 Project 2: Laravel REST API run script (run.sh) ==="

# 1) Go to the Laravel app directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/laravel-app"

echo "[1/5] Current directory: $(pwd)"

# 2) Make sure MySQL is running (may prompt for sudo password)
echo "[2/5] Ensuring MySQL server is running..."
if command -v service >/dev/null 2>&1; then
    sudo service mysql start || true
else
    echo "  - 'service' command not found, please start MySQL manually if needed."
fi

# 3) Install Composer dependencies if vendor/ is missing
if [ ! -d "vendor" ]; then
    echo "[3/5] Running 'composer install' (vendor directory not found)..."
    composer install --no-interaction --prefer-dist
else
    echo "[3/5] Skipping 'composer install' (vendor directory exists)."
fi

# 4) Ensure APP_KEY is set
if ! grep -q "^APP_KEY=base64:" .env 2>/dev/null; then
    echo "[4/5] APP_KEY not set or .env missing. Generating key..."
    # If .env doesn't exist, copy from example (won't overwrite existing)
    if [ ! -f ".env" ] && [ -f ".env.example" ]; then
        cp .env.example .env
        echo "  - Copied .env.example to .env (please verify DB settings match 'project2')."
    fi
    php artisan key:generate --force
else
    echo "[4/5] APP_KEY already set. Skipping key generation."
fi

# 5) Run database migrations
echo "[5/5] Running 'php artisan migrate'..."
php artisan migrate --force

echo "=== Starting Laravel development server on http://127.0.0.1:8000 ==="
echo "Press Ctrl+C to stop the server."

php artisan serve --host=0.0.0.0 --port=8000
