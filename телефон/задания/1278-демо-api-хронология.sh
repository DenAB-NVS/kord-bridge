#!/data/data/com.termux/files/usr/bin/bash
# 1278: ХРОНОЛОГИЯ ТАРГЕТА ЧЕРЕЗ ДЕМО-API ЕФРСБ (без QRATOR).
# 1236: рабочая схема — POST /v1/auth на bank-publications-
# demo.fedresurs.ru (демо-логин из публичной спецификации),
# затем /v1/messages?bankruptGuid=<guid>&includeContent=true
# и /v1/trade-messages?bankruptGuid=<guid> с Bearer.
# План: (1) проверить локальные хрон-*.json со времён 1236;
# (2) если таргета там нет — взять его guid из таргет-файлов
# и вытянуть хронологию по демо-API.
# Тела ответов локально; в эхо коды/счётчики/имена полей;
# токен и guid не печатаем.
# ~/ефрсб-разведка/
echo "== 1278: хронология через демо-API =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36"
API="https://bank-publications-demo.fedresurs.ru"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

echo "-- локальные хрон-*.json и торги-*.json со времён 1236 --"
for F in хрон-*.json торги-*.json; do
  [ -s "$F" ] && echo "$F: $(wc -c < "$F") байт, guid-вхождений $(grep -o '"guid"' "$F" | wc -l)"
done

CANDS=$(grep -ohE "$GPAT" таргет-досье.txt таргет-профили.csv 2>/dev/null | sort | uniq -c | sort -rn | awk '{print $2}' | head -3)
echo "guid-кандидатов: $(echo "$CANDS" | grep -c .)"

R=$(curl -s -m 45 -A "$UA" -X POST "$API/v1/auth" -H "Content-Type: application/json" \
  -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -z "$T" ]; then
  echo "токен не получен, ответ: $(printf '%s' "$R" | head -c 200)"
else
  echo "токен получен: да (длина ${#T})"
  N=0
  for G in $CANDS; do
    N=$((N+1))
    C=$(curl -s -m 60 -A "$UA" -H "Authorization: Bearer $T" \
      -o "хрон-таргета-$N.json" -w "%{http_code}" \
      "$API/v1/messages?bankruptGuid=$G&includeContent=true&limit=50&offset=0")
    SZ=$(wc -c < "хрон-таргета-$N.json")
    MSG=$(grep -o '"guid"' "хрон-таргета-$N.json" | wc -l)
    echo "кандидат $N, сообщения: HTTP $C, $SZ байт, guid-вхождений: $MSG"
    if [ "$C" = "200" ] && [ "$MSG" -gt 2 ]; then
      echo "-- имена полей сообщений (без значений) --"
      grep -ohE '"[a-zA-Z]+":' "хрон-таргета-$N.json" | sort -u | head -25
      C2=$(curl -s -m 60 -A "$UA" -H "Authorization: Bearer $T" \
        -o "торги-таргета-$N.json" -w "%{http_code}" \
        "$API/v1/trade-messages?bankruptGuid=$G&limit=50&offset=0")
      SZ2=$(wc -c < "торги-таргета-$N.json")
      MSG2=$(grep -o '"guid"' "торги-таргета-$N.json" | wc -l)
      echo "торги: HTTP $C2, $SZ2 байт, guid-вхождений: $MSG2"
      break
    fi
    sleep 1
  done
fi
echo "== 1278: конец =="
