#!/data/data/com.termux/files/usr/bin/bash
# 1171: КОНВЕЙЕР — справочник регионов и фильтр Москва/МО.
# 1170: найден сервис — baseUrl referencebook, GET referencebook/regions и referencebook/bankruptcategs.
# Только чтение, пауза 3 сек между запросами. Артефакты: ~/ефрсб-разведка/.
echo "== 1171: регионы и фильтр Москва =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"

echo "--- 1. справочник регионов ---"
C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH -H "Referer: https://bankrot.fedresurs.ru/bankrupts" -H "X-Requested-With: XMLHttpRequest" -o regions.json -w '%{http_code}' "$B/referencebook/regions")
echo "regions -> HTTP $C, $(wc -c < regions.json) байт"
head -c 400 regions.json
echo
MOS=$(grep -o '{[^{}]*Москв[^{}]*}' regions.json | head -2)
echo "объекты Москвы: $MOS"
MID=$(echo "$MOS" | head -1 | grep -o '"value":"[^"]*"' | head -1 | sed 's/.*"value":"//;s/"$//')
if [ -z "$MID" ]; then MID=$(echo "$MOS" | head -1 | grep -o '"value":[0-9]*' | head -1 | grep -o '[0-9]*'); fi
echo "ID Москвы: $MID"

if [ -n "$MID" ]; then
  echo "--- 2. должники Москвы (regionId=$MID) ---"
  sleep 3
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH -H "Referer: https://bankrot.fedresurs.ru/bankrupts" -H "X-Requested-With: XMLHttpRequest" -o moskva-1.json -w '%{http_code}' "$B/prsnbankrupts?limit=15&offset=0&regionId=$MID")
  echo "Москва -> HTTP $C, $(wc -c < moskva-1.json) байт"
  head -c 1200 moskva-1.json
  echo
  echo "--- 3. большая страница (limit=100) ---"
  sleep 3
  C=$(curl -s -m 90 -b cookies.txt -A "$UA" $HH -H "Referer: https://bankrot.fedresurs.ru/bankrupts" -H "X-Requested-With: XMLHttpRequest" -o moskva-2.json -w '%{http_code}' "$B/prsnbankrupts?limit=100&offset=0&regionId=$MID")
  echo "limit100 -> HTTP $C, $(wc -c < moskva-2.json) байт"
  grep -o '"region":"[^"]*"' moskva-2.json | sort | uniq -c | head -5
fi

echo "== 1171: конец =="
