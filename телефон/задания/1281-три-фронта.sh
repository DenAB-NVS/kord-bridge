#!/data/data/com.termux/files/usr/bin/bash
# 1281: ТРИ ФРОНТА ДО ХРОНОЛОГИИ ТАТГЕТА.
# (A) прод-контур bank-publications-prod.fedresurs.ru с демо-
# кредами из публичной спецификации (вдруг пускают);
# (B) демо v1/bankrupts?searchString=<ИНН> — вдруг у таргета
# другой bankruptGUID в REST-пространстве; (C) извлечь боевой
# маршрут сообщений из локальных JS банкрот-сайта и пробить
# его с cookies.txt (GET с query на банкрот-хосте работал, 1194).
# Тела локально; в эхо коды/размеры/счётчики/имена маршрутов.
# ~/ефрсб-разведка/
echo "== 1281: три фронта =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
G=$(grep -ohE "$GPAT" таргет-досье.txt таргет-профили.csv 2>/dev/null | sort | uniq -c | sort -rn | awk '{print $2}' | head -1)

INN=$(grep -ohE '"inn":"[0-9]{10,12}"' *.json 2>/dev/null | head -3)
INN=$(printf '%s' "$INN" | grep -oE '[0-9]{10,12}' | head -1)
[ -z "$INN" ] && INN=$(awk -F';' '$3 ~ /^[0-9]{10,12}$/ {print $3; exit}' база-должников.csv таргет-профили.csv 2>/dev/null)
echo "инн доступен: $([ -n "$INN" ] && echo да || echo нет)"

if [ -n "$G" ]; then
  echo "-- фронт A: прод-контур с демо-кредами --"
  R=$(curl -s -m 45 -A "$UA" -X POST "https://bank-publications-prod.fedresurs.ru/v1/auth" \
    -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
  T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
  if [ -n "$T" ]; then
    echo "прод-токен получен: да (длина ${#T})"
    C=$(curl -s -m 60 -A "$UA" -H "Authorization: Bearer $T" \
      -o прод-хрон-таргета.json -w "%{http_code}" \
      "https://bank-publications-prod.fedresurs.ru/v1/messages?bankruptGUID=$G&includeContent=true&limit=50&offset=0")
    echo "прод v1/messages: HTTP $C, $(wc -c < прод-хрон-таргета.json) байт, total: $(sed -n 's/.*"total":\([0-9]*\).*/\1/p' прод-хрон-таргета.json | head -1)"
  else
    echo "прод-токен: нет (ответ: $(printf '%s' "$R" | head -c 150))"
  fi

  echo "-- фронт B: демо v1/bankrupts по ИНН --"
  RD=$(curl -s -m 45 -A "$UA" -X POST "https://bank-publications-demo.fedresurs.ru/v1/auth" \
    -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
  TD=$(printf '%s' "$RD" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
  if [ -n "$TD" ] && [ -n "$INN" ]; then
    C=$(curl -s -m 60 -A "$UA" -H "Authorization: Bearer $TD" \
      -o демо-банкроты.json -w "%{http_code}" \
      "https://bank-publications-demo.fedresurs.ru/v1/bankrupts?searchString=$INN&limit=10&offset=0")
    echo "демо v1/bankrupts: HTTP $C, $(wc -c < демо-банкроты.json) байт, total: $(sed -n 's/.*"total":\([0-9]*\).*/\1/p' демо-банкроты.json | head -1)"
    GD=$(grep -ohE "$GPAT" демо-банкроты.json | head -1)
    if [ -n "$GD" ] && [ "$GD" != "$G" ]; then
      echo "в демо найден другой guid — пробуем v1/messages по нему"
      C=$(curl -s -m 60 -A "$UA" -H "Authorization: Bearer $TD" \
        -o демо-хрон-2.json -w "%{http_code}" \
        "https://bank-publications-demo.fedresurs.ru/v1/messages?bankruptGUID=$GD&includeContent=true&limit=50&offset=0")
      echo "демо v1/messages (новый guid): HTTP $C, $(wc -c < демо-хрон-2.json) байт, total: $(sed -n 's/.*"total":\([0-9]*\).*/\1/p' демо-хрон-2.json | head -1)"
    fi
  fi
fi

echo "-- фронт C: маршруты сообщений в локальных JS --"
ROUTES=$(grep -ohE '"[a-zA-Z0-9/_-]*(message|Message)[a-zA-Z0-9/_-]*"' msgchunk-*.js main.js runtime.js *.js 2>/dev/null | sort -u | head -12)
echo "$ROUTES"
R1=$(grep -ohE 'sfact[-_]?messages?[a-zA-Z0-9/_-]*' *.js 2>/dev/null | sort -u | head -1)
echo "кандидат маршрута: ${R1:-не найден}"

if [ -n "$R1" ] && [ -n "$G" ]; then
  echo "-- фронт C2: проба на банкрот-хосте с cookies --"
  C=$(curl -s -m 60 -A "$UA" -b cookies.txt \
    -H "Accept: application/json, text/plain, */*" \
    -H "Referer: https://bankrot.fedresurs.ru/messages" \
    -o хрон-банкрот-хост.json -w "%{http_code}" \
    "https://bankrot.fedresurs.ru/backend/$R1?bankruptGUID=$G&limit=15&offset=0")
  echo "банкрот-хост $R1: HTTP $C, $(wc -c < хрон-банкрот-хост.json) байт, guid-вхождений $(grep -o '"guid"' хрон-банкрот-хост.json | wc -l)"
fi
echo "== 1281: конец =="
