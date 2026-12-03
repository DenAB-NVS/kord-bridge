#!/data/data/com.termux/files/usr/bin/bash
# 1283: ПОЛНЫЙ ДОБОР ХРОНОЛОГИИ ТАТГЕТА ПО ДЕМО-REST.
# 1282: должник найден по ИНН (v1/bankrupts, total:1),
# v1/messages дал 2 сообщения с контентом. Теперь добираем:
# отчёты (v1/reports), торги (v1/trade-messages), цепочки
# (v1/messages/<guid>/linked) и собираем ЛОКАЛЬНОЕ досье
# хронологии (даты/типы/номера — только на телефоне).
# В эхо — только счётчики и диапазоны дат.
# ~/ефрсб-разведка/
echo "== 1283: полный добор хронологии =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
API="https://bank-publications-demo.fedresurs.ru"

INN=$(grep -ohE '"inn":"[0-9]{10,12}"' *.json 2>/dev/null | head -3)
INN=$(printf '%s' "$INN" | grep -oE '[0-9]{10,12}' | head -1)
[ -z "$INN" ] && INN=$(awk -F';' '$3 ~ /^[0-9]{10,12}$/ {print $3; exit}' база-должников.csv таргет-профили.csv 2>/dev/null)

R=$(curl -s -m 45 -A "$UA" -X POST "$API/v1/auth" -H "Content-Type: application/json" \
  -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
echo "токен: $([ -n "$T" ] && echo да || echo нет)"

if [ -n "$T" ] && [ -n "$INN" ]; then
  curl -s -m 60 -A "$UA" -H "Authorization: Bearer $T" \
    -o демо-банкроты-2.json "$API/v1/bankrupts?type=Person&inn=$INN&limit=10&offset=0"
  GD=$(grep -ohE "$GPAT" демо-банкроты-2.json | head -1)
  echo "должник: $([ -n "$GD" ] && echo найден || echo не-найден)"

  if [ -n "$GD" ]; then
    echo "-- сообщения (обновлённая выгрузка) --"
    C=$(curl -s -m 90 -A "$UA" -H "Authorization: Bearer $T" \
      -o хрон-демо-rest.json -w "%{http_code}" \
      "$API/v1/messages?bankruptGUID=$GD&includeContent=true&limit=500&offset=0")
    NM=$(sed -n 's/.*"total":\([0-9]*\).*/\1/p' хрон-демо-rest.json | head -1)
    echo "v1/messages: HTTP $C, total: ${NM}"

    echo "-- отчёты --"
    C=$(curl -s -m 90 -A "$UA" -H "Authorization: Bearer $T" \
      -o отчёты-таргета.json -w "%{http_code}" \
      "$API/v1/reports?bankruptGUID=$GD&limit=100&offset=0")
    NR=$(sed -n 's/.*"total":\([0-9]*\).*/\1/p' отчёты-таргета.json | head -1)
    echo "v1/reports: HTTP $C, $(wc -c < отчёты-таргета.json) байт, total: ${NR}"

    echo "-- торги --"
    C=$(curl -s -m 90 -A "$UA" -H "Authorization: Bearer $T" \
      -o торги-демо-rest.json -w "%{http_code}" \
      "$API/v1/trade-messages?bankruptGUID=$GD&limit=100&offset=0")
    NT=$(sed -n 's/.*"total":\([0-9]*\).*/\1/p' торги-демо-rest.json | head -1)
    echo "v1/trade-messages: HTTP $C, $(wc -c < торги-демо-rest.json) байт, total: ${NT}"

    echo "-- цепочки связанных сообщений --"
    I=0
    : > цепочки-таргета.json
    for MG in $(grep -oE '"guid":"[^"]*"' хрон-демо-rest.json | sed 's/"guid":"//;s/"//' | head -10); do
      I=$((I+1))
      C=$(curl -s -m 60 -A "$UA" -H "Authorization: Bearer $T" \
        -o "цепочка-$I.json" -w "%{http_code}" "$API/v1/messages/$MG/linked")
      echo "цепочка $I: HTTP $C, $(wc -c < цепочка-$I.json) байт"
      cat "цепочка-$I.json" >> цепочки-таргета.json
      sleep 1
    done

    echo "-- сборка локального досье (только на телефоне) --"
    {
      echo "# Хронология публикаций таргета (демо-REST ЕФРСБ)"
      echo "дата сборки: $(date +%F_%H-%M)"
      echo
      echo "## Сообщения"
      grep -oE '"datePublish":"[^"]*","content"' хрон-демо-rest.json | sed 's/"datePublish":"//;s/","content"//' | while read -r D; do echo "- $D"; done
      grep -oE '"number":"[^"]*"|"type":"[^"]*"' хрон-демо-rest.json | paste - - | head -20
      echo
      echo "## Отчёты"
      grep -oE '"datePublish":"[^"]*"' отчёты-таргета.json | sed 's/"datePublish":"//;s/"//' | head -30
      echo
      echo "## Торги"
      grep -oE '"datePublish":"[^"]*"' торги-демо-rest.json | sed 's/"datePublish":"//;s/"//' | head -30
    } > хронология-таргета.md
    echo "досье собрано: $(wc -c < хронология-таргета.md) байт"

    D1=$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' хрон-демо-rest.json отчёты-таргета.json торги-демо-rest.json 2>/dev/null | sort | head -1)
    D2=$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' хрон-демо-rest.json отчёты-таргета.json торги-демо-rest.json 2>/dev/null | sort | tail -1)
    echo "диапазон хронологии: ${D1:-нет} .. ${D2:-нет}"
    echo "всего записей (сообщения+отчёты+торги): $(( ${NM:-0} + ${NR:-0} + ${NT:-0} ))"
  fi
fi
echo "== 1283: конец =="
