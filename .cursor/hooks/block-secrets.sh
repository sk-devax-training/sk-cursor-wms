#!/bin/bash
# ============================================================
# [beforeReadFile] 민감 파일 읽기 차단
# ============================================================

INPUT=$(cat || true)
[ -z "$INPUT" ] && echo '{"permission":"allow"}' && exit 0

# stdin JSON에서 키 하나를 꺼낸다. python3가 없으면 python을 시도한다(Windows Git Bash 대응).
json_get() {
  local key="$1" py out
  for py in python3 python; do
    command -v "$py" > /dev/null 2>&1 || continue
    out=$(printf '%s' "$INPUT" | "$py" -c "
import sys, json
d = json.load(sys.stdin)
print(d.get('$key') or '', end='')
" 2>/dev/null) && { printf '%s' "$out"; return 0; }
  done
  return 1
}
FILE=$(json_get file_path) || FILE=""

[ -n "$FILE" ] || { echo '{"permission":"allow"}'; exit 0; }

if echo "$FILE" | grep -qiE '\.env$|\.env\.|id_rsa|\.pem$|credentials|secrets'; then
  BN=$(basename "$FILE" 2>/dev/null || echo "$FILE")
  echo "{\"permission\":\"deny\",\"user_message\":\"🔒 민감 파일 접근 차단: $BN\"}"
  exit 0
fi

echo '{"permission":"allow"}'
exit 0
