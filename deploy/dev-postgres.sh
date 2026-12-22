#!/usr/bin/env bash
set -euo pipefail

: "${ROADMAP_POSTGRES_USER:?Set the dev PostgreSQL username}"
: "${DEV_POSTGRES_PASSWORD:?Set the dev PostgreSQL password}"

loopback_url='^jdbc:postgresql://(127\.0\.0\.1|localhost):([0-9]+)/([a-zA-Z0-9_-]+)(\?.*)?$'
if [[ ! ${DEV_FLYWAY_URL:-} =~ $loopback_url ]]; then
    echo 'DEV_FLYWAY_URL must specify a local PostgreSQL host, port and database (for example, jdbc:postgresql://127.0.0.1:55432/roadmap_dev)' >&2
    exit 2
fi
export ROADMAP_POSTGRES_PORT="${BASH_REMATCH[2]}"
export ROADMAP_POSTGRES_DB="${BASH_REMATCH[3]}"

compose=(docker compose --project-name roadmap-dev-postgres -f compose.yaml -f deploy/compose.dev.yaml)
"${compose[@]}" up -d --wait --wait-timeout 90 postgres

"${compose[@]}" exec -T postgres sh -ec '
    PGPASSWORD=$(cat "$POSTGRES_PASSWORD_FILE") \
        psql -h 127.0.0.1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Xw -v ON_ERROR_STOP=1 -c "SELECT 1" >/dev/null
'
