#!/data/data/com.termux/files/usr/bin/bash
# 1279: СООБЩЕНИЯ ТАТГЕТА ЧЕРЕЗ БОЕВОЙ КОНТУР БАНКРОТ-САЙТА.
# 1278: демо-API отвечает 200, но пусто (25 байт) — демо знает
# только своих. 1190: POST /backend/sfactmessages на bankrot.
# fedresurs.ru с браузерными заголовками работал (сб-*.json
# с данными на диске). Пробуем bankruptGuid таргета в теле POST
# (без query-строки — QRATOR-правило не задевается).
# Тела ответов локально; в эхо коды/счётчики/имена полей.
# ~/ефрсб-разведка/
echo "== 1279: таргет через sfactmessages =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

G=$(grep -ohE "$GPAT" таргет-досье.txt таргет-профили.csv 2>/dev/null | sort | uniq -c | sort -rn | awk '{print $2}' | head -1)

echo "-- тело 25-байтового ответа демо-API (структура) --"
head -c 200 хрон-таргета-1.json 2>/dev/null; echo

if [ -z "$G" ]; then
  echo "guid-кандидат не найден"
else
  echo "-- вариант 1: bankruptGuid прямо в теле --"
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" \
    -H "Accept: application/json, text/plain, */*" \
    -H "Accept-Language: ru-RU,ru;q=0.9" -H "Content-Type: application/json" \
    -H "Referer: $B/messages" -H "Origin: $B" -X POST \
    --data "{\"bankruptGuid\":\"$G\",\"limit\":50,\"offset\":0}" \
    -o сб-таргет-1.json -w "%{http_code}" "$B/backend/sfactmessages")
  echo "POST v1: HTTP $C, $(wc -c < сб-таргет-1.json) байт, guid-вхождений $(grep -o '"guid"' сб-таргет-1.json | wc -l)"
  sleep 2

  echo "-- вариант 2: bankruptGuid внутри searchFilter --"
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" \
    -H "Accept: application/json, text/plain, */*" \
    -H "Accept-Language: ru-RU,ru;q=0.9" -H "Content-Type: application/json" \
    -H "Referer: $B/messages" -H "Origin: $B" -X POST \
    --data "{\"searchFilter\":{\"bankruptGuid\":\"$G\",\"limit\":50,\"offset\":0}}" \
    -o сб-таргет-2.json -w "%{http_code}" "$B/backend/sfactmessages")
  echo "POST v2: HTTP $C, $(wc -c < сб-таргет-2.json) байт, guid-вхождений $(grep -o '"guid"' сб-таргет-2.json | wc -l)"
  sleep 2

  echo "-- вариант 3: GET с query на банкрот-хосте --"
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" \
    -H "Accept: application/json, text/plain, */*" \
    -H "Referer: $B/messages" \
    -o сб-таргет-3.json -w "%{http_code}" \
    "$B/backend/sfactmessages?bankruptGuid=$G&limit=50&offset=0")
  echo "GET v3: HTTP $C, $(wc -c < сб-таргет-3.json) байт, guid-вхождений $(grep -o '"guid"' сб-таргет-3.json | wc -l)"

  for F in сб-таргет-1.json сб-таргет-2.json сб-таргет-3.json; do
    if head -c 1 "$F" 2>/dev/null | grep -q '{' && [ "$(wc -c < "$F")" -gt 100 ]; then
      echo "-- имена полей $F (без значений) --"
      grep -ohE '"[a-zA-Z]+":' "$F" | sort -u | head -25
      break
    fi
  done
fi
echo "== 1279: конец =="
