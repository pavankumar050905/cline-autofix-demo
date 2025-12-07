#!/usr/bin/env bash
set -euo pipefail
LOGS_PATH="$1"
OUT="./summary.json"

# If no log file found
if [[ ! -f "$LOGS_PATH" ]]; then
  echo "{\"error\":\"logs not found\"}" > "$OUT"
  exit 0
fi

# Extract failure lines
FAIL_LINES=$(grep -E "FAIL|FAILED|Error|Exception" "$LOGS_PATH" || true)
FIRST_FAIL=$(echo "$FAIL_LINES" | head -n 1 | sed 's/"/\\"/g')

# Write summary.json
cat > "$OUT" <<EOF
{
  "summary": "$(echo "$FIRST_FAIL" | sed -e 's/"/\\"/g')",
  "fail_count": $(echo "$FAIL_LINES" | wc -l),
  "fail_preview": "$(echo "$FAIL_LINES" | sed -n '1,10p' | tr '\n' ' ' | sed -e 's/"/\\"/g')"
}
EOF

echo "Wrote $OUT"
