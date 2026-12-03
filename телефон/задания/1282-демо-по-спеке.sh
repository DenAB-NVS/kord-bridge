#!/data/data/com.termux/files/usr/bin/bash
# 1282: ДЕМО v1/bankrupts ПО ПРАВИЛЬНЫМ ПАРАМЕТРАМ + ХРОНОЛОГИЯ.
# 1281: v1/bankrupts дал 400 — мы писали searchString, а по
# спецификации 1.3.0 нужны type=Person и inn. Пробуем точно
# по спеке; если должник найдётся — тянем v1/messages с
# bankruptGUID и includeContent (полная хронология с XML).
# Тела локально; в эхо коды/размеры/total/счётчики.
# ~/ефрсб-разведка/
echo "== 1282: демо v1/bankrupts по спеке =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

INN=$(grep -ohE '"inn":"[0-9]{10,12}"' *.json 2>/dev/null | head -3)
INN=$(printf '%s' "$INN" | grep -oE '[0-9]{10,12}' | head -1)
[ -z "$INN" ] && INN=$(awk -F';' '$3 ~ /^[0-9]{10,12}$/ {print $3; exit}' база-должников.csv таргет-профили.csv 2>/dev/null)
echo "инн доступен: $([ -n "$INN" ] && echo да || echo нет)"

echo "-- тело ошибки 400 из 1281 (текст ошибки) --"
head -c 300 демо-банкроты.json 2>/dev/null; echo

RD=$(curl -s -m 45 -A "$UA" -X POST "https://bank-publications-demo.fedresurs.ru/v1/auth" \
  -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$RD" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')

echo "токен: $([ -n "$T" ] && echo да || echo нет)"

if [ -n "$T" ] && [ -n "$INN" ]; then
  echo "-- v1/bankrupts?type=Person&inn=<скрыт> --"
  C=$(curl -s -m 60 -A "$UA" -H "Authorization: Bearer $T" \
    -o демо-банкроты-2.json -w "%{http_code}" \
    "https://bank-publications-demo.fedresurs.ru/v1/bankrupts?type=Person&inn=$INN&limit=10&offset=0")
  echo "v1/bankrupts: HTTP $C, $(wc -c < демо-банкроты-2.json) байт, total: $(sed -n 's/.*"total":\([0-9]*\).*/\1/p' демо-банкроты-2.json | head -1)"

  GD=$(grep -ohE "$GPAT" демо-банкроты-2.json | head -1)
  echo "должник найден: $([ -n "$GD" ] && echo да || echo нет)"

  if [ -n "$GD" ]; then
    echo "-- хронология: v1/messages по найденному guid --"
    C=$(curl -s -m 90 -A "$UA" -H "Authorization: Bearer $T" \
      -o хрон-демо-rest.json -w "%{http_code}" \
      "https://bank-publications-demo.fedresurs.ru/v1/messages?bankruptGUID=$GD&includeContent=true&limit=100&offset=0")
    echo "v1/messages: HTTP $C, $(wc -c < хрон-демо-rest.json) байт, total: $(sed -n 's/.*"total":\([0-9]*\).*/\1/p' хрон-демо-rest.json | head -1)"
    if [ "$C" = "200" ] && [ "$(wc -c < хрон-демо-rest.json)" -gt 100 ]; then
      echo "-- имена полей (без значений) --"
      grep -ohE '"[a-zA-Z]+":' хрон-демо-rest.json | sort -u | head -15
      echo "-- сообщения по датам (только счётчик) --"
      grep -o '"datePublish":"[0-9-]*' хрон-демо-rest.json | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | sort | uniq -c | head -20
    fi
  fi
fi
echo "== 1282: конец =="
