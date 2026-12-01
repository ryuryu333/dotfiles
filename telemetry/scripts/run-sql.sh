#!/usr/bin/env bash
set -euo pipefail

readonly http_url="http://127.0.0.1:4000"
sql_file="sql/$1.sql"

if [[ ! -f "${sql_file}" ]]; then
  echo "SQL file not found: ${sql_file}" >&2
  exit 1
fi

curl --silent --show-error --fail-with-body \
  --data-urlencode "sql@${sql_file}" \
  "${http_url}/v1/sql" |
  jq .
