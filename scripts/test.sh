#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

# Load local environment
if [[ -f .env ]]; then
    set -a
    source .env
    set +a
fi

export GATEWAY_URL="${GATEWAY_URL:-http://localhost:8080}"
export REDIS_URL="${REDIS_URL:-redis://127.0.0.1:6379}"

export POSTGRES_USER="${POSTGRES_USER:-app}"
export POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-app_password}"

export DATABASE_BASE_URL="${DATABASE_BASE_URL:-postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@127.0.0.1:5432}"

export PRODUCT_DIRECT_URL="${PRODUCT_DIRECT_URL:-http://127.0.0.1:3002}"

export ADMIN_EMAIL="${ADMIN_EMAIL:-admin@shop.local}"
export ADMIN_PASSWORD="${ADMIN_PASSWORD:-admin123}"

# Install dependencies if missing
if [[ ! -d "$ROOT_DIR/tests/node_modules" ]]; then
    npm ci --prefix "$ROOT_DIR/tests" --no-audit --no-fund
fi

cd "$ROOT_DIR/tests"

echo "===== API + INTEGRATION TESTS ====="
node --test --test-concurrency=1 e2e.test.js

echo "===== FRONTEND BROWSER TESTS ====="

if node -e "require.resolve('playwright')" >/dev/null 2>&1; then
    node --test --test-concurrency=1 ui.test.js
else
    echo "ERROR: Playwright is not installed."
    exit 1
fi

echo "===== ALL TESTS COMPLETED SUCCESSFULLY ====="
