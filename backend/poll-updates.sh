#!/bin/bash
# Usage: ./poll-updates.sh [case_id]
#   or:  CASE_ID=<uuid> ./poll-updates.sh
# Polls GET /api/conversation/updates every 10s. If case_id is provided, sends ?case_id=<case_id> (required by current API).
# Response: { "case_id", "thread_id", "Defence", "Plaintiff" }; buffers clear after each response.
BASE_URL="http://localhost:3001/api/conversation/updates"
INTERVAL="${POLL_INTERVAL:-10}"
case_id="${1:-$CASE_ID}"
if [[ -n "$case_id" ]]; then
  URL="${BASE_URL}?case_id=${case_id}"
else
  URL="$BASE_URL"
fi
while true; do
  echo "--- $(date) ---"
  res=$(curl -s "$URL")
  echo "$res" | jq .
  echo "$res" | jq -r 'if .error then empty elif (.Defence != null and .Defence != "") or (.Plaintiff != null and .Plaintiff != "") then "Defence: \(.Defence // "")\nPlaintiff: \(.Plaintiff // "")" else empty end'
  sleep "$INTERVAL"
done
