#!/bin/bash
# ============================================================
# [afterFileEdit] 파일 수정 후 자동 포맷팅
# Java → google-java-format (설치되어 있으면)
# JS/HTML/CSS → prettier (설치되어 있으면)
# ============================================================

INPUT=$(cat || true)
[ -z "$INPUT" ] && echo '{}' && exit 0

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

[ -n "$FILE" ] && [ -f "$FILE" ] || { echo '{}'; exit 0; }

if [[ "$FILE" == *.java ]]; then
  which google-java-format > /dev/null 2>&1 && google-java-format --replace "$FILE" 2>/dev/null
fi

if [[ "$FILE" =~ \.(js|html|css|vue)$ ]]; then
  which npx > /dev/null 2>&1 && npx prettier --write "$FILE" 2>/dev/null
fi

echo '{}'
exit 0
