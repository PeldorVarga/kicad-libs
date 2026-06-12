#!/usr/bin/env bash
# Rebuild parts.db from parts.sql. Run after `git pull` or schema edits.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

if [[ ! -f parts.sql ]]; then
    echo "error: parts.sql not found in $repo_root" >&2
    exit 1
fi

rm -f parts.db
sqlite3 parts.db < parts.sql

echo "rebuilt parts.db from parts.sql ($(wc -l < parts.sql) lines)"
