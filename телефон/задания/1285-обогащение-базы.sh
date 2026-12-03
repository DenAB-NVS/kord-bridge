#!/data/data/com.termux/files/usr/bin/bash
# 1285: ОБОГАЩЕНИЕ БАЗЫ — СЧЁТЧИКИ ПУБЛИКАЦИЙ ПО ВСЕМ ДОЛЖНИКАМ.
# 1282-1284: рабочий маршрут демо-REST (v1/bankrupts?type=Person&
# inn -> guid -> v1/messages total) отработан на таргете. Теперь
# прогоняем его по базе-должников.csv — возобновляемая партия
# по 5 должников за прогон. Результат — локальный CSV
# база-счётчик-публикаций.csv (инн;total;дата1;дата2).
# В эхо — только счётчики и прогресс, без ИНН и значений.
# ~/ефрсб-разведка/
echo "== 1285: обогащение базы публикациями =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36"
API="https://bank-publications-demo.fedresurs.ru"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
BATCH=5

[ -f база-счётчик-публикаций.csv ] || echo "инн;total;первая;последняя" > база-счётчик-публикаций.csv
DONE=$(tail -n +2 база-счётчик-публикаций.csv | cut -d';' -f1 | sort -u)

echo "в базе: $(tail -n +2 база-должников.csv 2>/dev/null | wc -l) должников; обработано: $(echo "$DONE" | grep -c .)"

R=$(curl -s -m 45 -A "$UA" -X POST "$API/v1/auth" -H "Content-Type: application/json" \
  -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
echo "токен: $([ -n "$T" ] && echo да || echo нет)"

if [ -n "$T" ]; then
  N=0; FOUND=0; MSGS=0
  tail -n +2 база-должников.csv 2>/dev/null | awk -F';' '$3 ~ /^[0-9]{10,12}$/ {print $3}' | sort -u | while read -r INN; do
    echo "$DONE" | grep -qx "$INN" && continue
    [ "$N" -ge "$BATCH" ] && break
    N=$((N+1))
    curl -s -m 30 -A "$UA" -H "Authorization: Bearer $T" \
      -o поиск-банкрота.json "$API/v1/bankrupts?type=Person&inn=$INN&limit=5&offset=0"
    GD=$(grep -ohE "$GPAT" поиск-банкрота.json | head -1)
    if [ -n "$GD" ]; then
      FOUND=$((FOUND+1))
      curl -s -m 30 -A "$UA" -H "Authorization: Bearer $T" \
        -o хрон-беглая.json \
        "$API/v1/messages?bankruptGUID=$GD&includeContent=false&limit=500&offset=0"
      TT=$(sed -n 's/.*"total":\([0-9]*\).*/\1/p' хрон-беглая.json | head -1)
      D1=$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' хрон-беглая.json | sort | head -1)
      D2=$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' хрон-беглая.json | sort | tail -1)
      echo "$INN;${TT:-0};${D1:-};${D2:-}" >> база-счётчик-публикаций.csv
      MSGS=$((MSGS + ${TT:-0}))
    else
      echo "$INN;0;;;" >> база-счётчик-публикаций.csv
    fi
    sleep 1
  done
  echo "партия: обработано $N, найдено в реестре $FOUND, сообщений суммарно $MSGS"
  echo "осталось в очереди: $(tail -n +2 база-должников.csv 2>/dev/null | awk -F';' '$3 ~ /^[0-9]{10,12}$/ {print $3}' | sort -u | grep -cvxF -f <(tail -n +2 база-счётчик-публикаций.csv | cut -d';' -f1) 2>/dev/null || echo '?')"
  echo "итог в базе-счётчик: $(tail -n +2 база-счётчик-публикаций.csv | wc -l) записей"
fi
echo "== 1285: конец =="
