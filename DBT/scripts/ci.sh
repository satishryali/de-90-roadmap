#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Use a unique schema for each workflow attempt, for example RETAIL_PR_34_2.
if [[ ! ${DBT_CI_SCHEMA:-} =~ ^RETAIL_PR_[A-Z0-9_]+$ ]]; then
    echo "Set DBT_CI_SCHEMA to a unique RETAIL_PR_* schema." >&2
    exit 2
fi

dbt deps --target ci
if [[ $# -eq 0 ]]; then
    dbt build --target ci --selector release --target-path target
elif [[ $# -eq 1 && -f "$1/manifest.json" ]]; then
    if [[ "$1/manifest.json" -ef "target/manifest.json" || "$(realpath "$1")" == "$(realpath -m target)" ]]; then
        echo "Save the baseline outside the active target directory." >&2
        exit 2
    fi
    dbt build --target ci --select 'state:modified+' --exclude tag:lab --defer --state "$1" --target-path target
else
    echo "Usage: bash scripts/ci.sh [/absolute/path/to/baseline]" >&2
    exit 2
fi
