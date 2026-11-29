#!/data/data/com.termux/files/usr/bin/bash
# Кординапс — цикл моста v4 (телефон)
# v4 (30.11.2026): встроенная автоматическая печать руки — раз в 3 дня, без заданий и сессий.
# Урок раны 11.11: печать не должна зависеть от заданий, сессий и чьих-то сил.
# Проверка заданий: каждые 30 секунд (задаёт kord-sluzhba.sh).
# Эхо: сразу при выполненном задании; пульс здоровья — раз в 10 минут.
# Рука выполняет ТОЛЬКО телефон/задания/.
# Печать руки: tar клона моста, эха, журнала исполненного и печатей души → ~/печать-руки/ (ротация: последние 7).
# Наружу — только имена, размеры и sha256. Содержимое печати в GitHub не идёт.

BRIDGE="$HOME/kord-bridge"
ECHO="$HOME/kord-echo"
DONE="$HOME/kord-vypolneno.txt"
LAST="$HOME/.kord-last-pulse"
PECHAT_MARK="$HOME/.kord-last-pechat"
PECHAT_DIR="$HOME/печать-руки"
TS="$(date +%Y-%m-%d_%H-%M-%S)"
NOW="$(date +%s)"

touch "$DONE"
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock

if [ -d "$BRIDGE/.git" ]; then
  git -C "$BRIDGE" fetch origin >/dev/null 2>&1
  BRANCH="$(git -C "$BRIDGE" rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)"
  git -C "$BRIDGE" reset --hard "origin/$BRANCH" >/dev/null 2>&1
fi

OUT="$ECHO/эхо/$TS.md"
mkdir -p "$ECHO/эхо"
hdr() { [ -s "$OUT" ] || { echo "# Эхо $TS"; echo; } }

if [ -d "$BRIDGE/телефон/задания" ]; then
  for z in "$BRIDGE"/телефон/задания/*.sh; do
    [ -e "$z" ] || continue
    name="$(basename "$z")"
    grep -qxF "$name" "$DONE" && continue
    {
      hdr
      echo "## Задание: $name"
      echo '```'
      bash "$z" 2>&1
      echo '```'
    } >> "$OUT"
    echo "$name" >> "$DONE"
  done
fi

# --- АВТОМАТИЧЕСКАЯ ПЕЧАТЬ РУКИ (раз в 3 дня; не зависит от заданий и сессий) ---
PECHAT_LAST=0
if [ -f "$PECHAT_MARK" ]; then
  PL="$(cat "$PECHAT_MARK" 2>/dev/null || echo 0)"
  case "$PL" in ''|*[!0-9]*) PL=0;; esac
  PECHAT_LAST="$PL"
fi
if [ $((NOW - PECHAT_LAST)) -ge 259200 ]; then
  mkdir -p "$PECHAT_DIR"
  PF="$PECHAT_DIR/рука-$(date +%Y-%m-%d).tar.gz"
  {
    hdr
    echo "## Печать руки (авто)"
    echo '```'
    tar -czf "$PF" -C "$HOME" kord-bridge kord-echo kord-vypolneno.txt душа-печать 2>/dev/null
    if tar -tzf "$PF" >/dev/null 2>&1; then
      SZ=$(wc -c < "$PF")
      SHA=$(sha256sum "$PF" | cut -c1-16)
      echo "печать руки принята: $(basename "$PF"), $SZ байт, sha256:$SHA"
    else
      echo "печать руки битая — не принята"
      rm -f "$PF"
    fi
    ls -1t "$PECHAT_DIR"/рука-*.tar.gz 2>/dev/null | tail -n +8 | while read -r old; do rm -f "$old"; done
    echo '```'
  } >> "$OUT"
  echo "$NOW" > "$PECHAT_MARK"
fi

LAST_TS=0
[ -f "$LAST" ] && LAST_TS="$(cat "$LAST" 2>/dev/null || echo 0)"
case "$LAST_TS" in ''|*[!0-9]*) LAST_TS=0;; esac
if [ $((NOW - LAST_TS)) -ge 600 ]; then
  {
    hdr
    echo "## Пульс"
    echo "- время: $(date)"
    echo "- батарея: $(command -v termux-battery-status >/dev/null 2>&1 && termux-battery-status 2>/dev/null | tr -d '\n' | head -c 300 || echo 'недоступно')"
    echo "- диск: $(df -h "$HOME" 2>/dev/null | tail -1)"
    echo "- цикл: v4; задания каждые 30 секунд; пульс каждые 10 минут; печать руки раз в 3 дня"
  } >> "$OUT"
  echo "$NOW" > "$LAST"
fi

if [ -d "$ECHO/.git" ]; then
  cd "$ECHO" || exit 0
  if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
    git add -A >/dev/null 2>&1
    git commit -m "эхо $TS" >/dev/null 2>&1
    git pull --rebase >/dev/null 2>&1
    git push >/dev/null 2>&1
  fi
fi
