#!/data/data/com.termux/files/usr/bin/bash
# 1287: ПРОБУЖДЕНИЕ + WAKELOCK + ПАРТИЯ.
# Телефон молчал с 14:51 — Android усыпил Termux. При
# возобновлении цикла сначала берём wakelock (чтобы сон
# не повторился), затем продолжаем обогащение базы
# партией по 5 (как в 1286, счётчики через файлы).
# ~/ефрсб-разведка/
echo "== 1287: пробуждение + партия =="

termux-wake-lock 2>/dev/null && echo "wakelock: взят" || echo "wakelock: недоступен (не критично)"

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36"
API="https://bank-publications-demo.fedresurs.ru"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
BATCH=5

[ -f база-счётчик-публикаций.csv ] || echo "инн;total;первая;последняя" > база-счётчик-публикаций.csv
DONE=$(tail -n +2 база-счётчик-публикаций.csv | cut -d';' -f1 | sort -u)
INQUEUE=$(tail -n +2 база-должников.csv 2>/dev/null | awk -F';' '$3 ~ /^[0-9]{10,12}$/ {print $3}' | sort -u | wc -l)
echo "в базе: $(tail -n +2 база-должников.csv 2>/dev/null | wc -l) строк, уникальных ИНН: $INQUEUE; обработано всего: $(echo "$DONE" | grep -c .)"

R=$(curl -s -m 45 -A "$UA" -X POST "$API/v1/auth" -H "Content-Type: application/json" \
  -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
echo "токен: $([ -n "$T" ] && echo да || echo нет)"

if [ -n "$T" ]; then
  : > /tmp/c1287-n; : > /tmp/c1287-found; : > /tmp/c1287-msgs
  tail -n +2 база-должников.csv 2>/dev/null | awk -F';' '$3 ~ /^[0-9]{10,12}$/ {print $3}' | sort -u | while read -r INN; do
    echo "$DONE" | grep -qx "$INN" && continue
    [ "$(wc -l < /tmp/c1287-n)" -ge "$BATCH" ] && break
    echo x >> /tmp/c1287-n
    curl -s -m 30 -A "$UA" -H "Authorization: Bearer $T" \
      -o поиск-банкрота.json "$API/v1/bankrupts?type=Person&inn=$INN&limit=5&offset=0"
    GD=$(grep -ohE "$GPAT" поиск-банкрота.json | head -1)
    if [ -n "$GD" ]; then
      echo x >> /tmp/c1287-found
      curl -s -m 30 -A "$UA" -H "Authorization: Bearer $T" \
        -o хрон-беглая.json \
        "$API/v1/messages?bankruptGUID=$GD&includeContent=false&limit=500&offset=0"
      TT=$(sed -n 's/.*"total":\([0-9]*\).*/\1/p' хрон-беглая.json | head -1)
      D1=$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' хрон-беглая.json | sort | head -1)
      D2=$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' хрон-беглая.json | sort | tail -1)
      echo "$INN;${TT:-0};${D1:-};${D2:-}" >> база-счётчик-публикаций.csv
      [ -n "${TT:-0}" ] && printf '%s\n' "$TT" >> /tmp/c1287-msgs
    else
      echo "$INN;0;;;" >> база-счётчик-публикаций.csv
    fi
    sleep 1
  done
  MSGSUM=$(awk '{s+=$1} END {print s+0}' /tmp/c1287-msgs)
  N=$(wc -l < /tmp/c1287-n); F=$(wc -l < /tmp/c1287-found)
  echo "партия: обработано $N, найдено в реестре $F, сообщений суммарно $MSGSUM"
  echo "с публикациями: $(awk -F';' '$2>0' база-счётчик-публикаций.csv | wc -l) записей всего"
  echo "осталось в очереди: $((INQUEUE - $(tail -n +2 база-счётчик-публикаций.csv | cut -d';' -f1 | sort -u | wc -l)))"
  echo "итог в базе-счётчик: $(tail -n +2 база-счётчик-публикаций.csv | wc -l) записей"
  rm -f /tmp/c1287-n /tmp/c1287-found /tmp/c1287-msgs
fi
echo "== 1287: конец =="
