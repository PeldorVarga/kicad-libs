#!/usr/bin/env bash
# Dump parts.db to parts.sql. Run after making changes in sqlite3 before commit.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

if [[ ! -f parts.db ]]; then
    echo "error: parts.db not found. Run scripts/rebuild_db.sh first." >&2
    exit 1
fi

# Preserve the header comment at the top of parts.sql
header=$(cat <<'EOF'
-- Personal KiCad parts database
-- Source of truth for schema + data. parts.db is regenerated from this file.
-- Rebuild:  ./scripts/rebuild_db.sh
-- Dump:     ./scripts/dump_db.sh

EOF
)

{
    printf '%s\n' "$header"
    sqlite3 parts.db .dump
} > parts.sql.tmp

mv parts.sql.tmp parts.sql
echo "dumped parts.db -> parts.sql"
