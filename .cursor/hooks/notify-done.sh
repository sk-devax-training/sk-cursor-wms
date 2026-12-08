#!/bin/bash
# ============================================================
# [stop] 에이전트 작업 완료 시 알림(macOS·Linux) + 로그 기록
# Windows(Git Bash)에서는 알림 없이 로그만 남긴다.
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
STATUS=$(json_get status) || STATUS=""
[ -n "$STATUS" ] || STATUS="unknown"

# 데스크톱 알림: macOS는 osascript, Linux는 notify-send. 둘 다 없으면 건너뛴다.
if command -v osascript > /dev/null 2>&1; then
  osascript -e "display notification \"상태: $STATUS\" with title \"Cursor Agent\" subtitle \"작업 완료\" sound name \"Glass\"" 2>/dev/null
elif command -v notify-send > /dev/null 2>&1; then
  notify-send "Cursor Agent" "작업 완료 (상태: $STATUS)" 2>/dev/null
fi

# 로그 기록
LOG_DIR=".cursor/logs"
mkdir -p "$LOG_DIR"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] status=$STATUS" >> "$LOG_DIR/agent-history.log"
echo "$INPUT" >> "$LOG_DIR/agent-history.log"
echo "---" >> "$LOG_DIR/agent-history.log"

echo '{}'
exit 0
