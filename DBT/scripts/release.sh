#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# -gt 1 || ( $# -eq 1 && $1 != "--full-refresh" ) ]]; then
    echo "Usage: bash scripts/release.sh [--full-refresh]" >&2
    exit 2
fi

# The scheduler must finish ingestion before launching this job and serialize
# all writers to the candidate schemas. flock also blocks local overlaps.
mkdir -p artifacts
exec 9>artifacts/.release.lock
flock -n 9 || { echo "A release is already running on this host." >&2; exit 1; }

run_dir=$(mktemp -d "artifacts/run_$(date -u +%Y%m%dT%H%M%SZ)_XXXXXX")
release_id=${run_dir##*/}
export DBT_LOG_PATH="$run_dir/logs"
echo "Release $release_id; artifacts: $run_dir"

dbt source freshness --target prod --select source:raw --target-path "$run_dir/freshness"
if [[ $# -eq 1 ]]; then
    dbt build --target prod --selector release --full-refresh --target-path "$run_dir/build"
else
    dbt build --target prod --selector release --target-path "$run_dir/build"
fi
dbt run-operation publish_daily_sales --target prod --target-path "$run_dir/publish" \
    --args "{release_id: '$release_id'}"
