#!/data/data/com.termux/files/usr/bin/bash
# 1280: POST-ОБКЛАДКА ПОРТАЛА — ЛЕНТА БЕЗ QUERY-СТРОКИ.
# 1273-1275: QRATOR на fedresurs.ru режет только GET с query
# (без параметров /main и /bankruptcy давали 200). POST с телом
# JSON не имеет query-строки — правило не задевается. Пробуем
# (1) POST /backend/persons/<guid>/publications и (2) боевой
# раздел sfact-messages (1268) с bankruptGuid в теле.
# Тела ответов локально; в эхо коды/счётчики/имена полей.
# ~/ефрсб-разведка/
echo "== 1280: POST-обкладка портала =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36"
P="https://fedresurs.ru"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

G=$(grep -ohE "$GPAT" таргет-досье.txt таргет-профили.csv 2>/dev/null | sort | uniq -c | sort -rn | awk '{print $2}' | head -1)

if [ -z "$G" ]; then
  echo "guid-кандидат не найден"
else
  echo "-- прогрев QRATOR (без query, куку в jar) --"
  CW=$(curl -s -m 45 -A "$UA" --compressed -c qrator-jar.txt \
    -H "Accept: application/json, text/plain, */*" \
    -H "Referer: $P/entity/person" -o /dev/null -w "%{http_code}" \
    "$P/backend/persons/$G/main")
  echo "прогрев: HTTP $CW"
  sleep 2

  echo "-- вариант 1: POST publications с телом --"
  C=$(curl -s -m 60 -A "$UA" --compressed -b qrator-jar.txt -c qrator-jar.txt \
    -H "Accept: application/json, text/plain, */*" \
    -H "Content-Type: application/json" \
    -H "Origin: $P" -H "Referer: $P/entity/person/$G" \
    -X POST --data "{\"offset\":0,\"limit\":10}" \
    -o лента-post-1.json -w "%{http_code}" \
    "$P/backend/persons/$G/publications")
  echo "POST v1: HTTP $C, $(wc -c < лента-post-1.json) байт, guid-вхождений $(grep -o '"guid"' лента-post-1.json | wc -l)"
  sleep 2

  echo "-- вариант 2: POST sfact-messages с bankruptGuid --"
  C=$(curl -s -m 60 -A "$UA" --compressed -b qrator-jar.txt -c qrator-jar.txt \
    -H "Accept: application/json, text/plain, */*" \
    -H "Content-Type: application/json" \
    -H "Origin: $P" -H "Referer: $P/sfactmessages" \
    -X POST --data "{\"bankruptGuid\":\"$G\",\"limit\":15,\"offset\":0}" \
    -o лента-post-2.json -w "%{http_code}" \
    "$P/backend/sfact-messages")
  echo "POST v2: HTTP $C, $(wc -c < лента-post-2.json) байт, guid-вхождений $(grep -o '"guid"' лента-post-2.json | wc -l)"
  sleep 2

  echo "-- вариант 3: POST sfact-messages c searchFilter --"
  C=$(curl -s -m 60 -A "$UA" --compressed -b qrator-jar.txt -c qrator-jar.txt \
    -H "Accept: application/json, text/plain, */*" \
    -H "Content-Type: application/json" \
    -H "Origin: $P" -H "Referer: $P/sfactmessages" \
    -X POST --data "{\"searchFilter\":{\"bankruptGuid\":\"$G\",\"limit\":15,\"offset\":0}}" \
    -o лента-post-3.json -w "%{http_code}" \
    "$P/backend/sfact-messages")
  echo "POST v3: HTTP $C, $(wc -c < лента-post-3.json) байт, guid-вхождений $(grep -o '"guid"' лента-post-3.json | wc -l)"

  for F in лента-post-1.json лента-post-2.json лента-post-3.json; do
    if head -c 1 "$F" 2>/dev/null | grep -q '{' && [ "$(wc -c < "$F")" -gt 100 ]; then
      echo "-- имена полей $F (без значений) --"
      grep -ohE '"[a-zA-Z]+":' "$F" | sort -u | head -25
      break
    fi
  done
fi
echo "== 1280: конец =="
