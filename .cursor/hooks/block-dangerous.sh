#!/bin/bash
# ============================================================
# [beforeShellExecution] 위험한 셸 명령 차단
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
CMD=$(json_get command) || CMD=""

if echo "$CMD" | grep -qiE 'rm\s+-rf\s+/|drop\s+database|truncate\s+table|:()\{.*\|.*\};:'; then
  echo '{"permission":"deny","user_message":"⛔ 위험한 명령이 차단되었습니다."}'
  exit 0
fi

if echo "$CMD" | grep -qiE 'mysql.*prod|psql.*prod|mongo.*prod'; then
  echo '{"permission":"deny","user_message":"⛔ 프로덕션 DB 접속이 차단되었습니다."}'
  exit 0
fi

echo '{"permission":"allow"}'
exit 0
