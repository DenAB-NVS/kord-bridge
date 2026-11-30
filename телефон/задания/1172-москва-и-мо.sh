#!/data/data/com.termux/files/usr/bin/bash
# 1172: КОНВЕЙЕР — финальный тест: Москва regionId=45 (из справочника) и МО.
# 1171: справочник открыт, Москва id=45. Извлекатель споткнулся на формате — теперь ID известен напрямую.
# Только чтение, пауза 3 сек между запросами. Артефакты: ~/ефрсб-разведка/.
echo "== 1172: фильтр Москва и МО =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"

MOID=$(grep -o '{"id":[0-9]*,"name":"Московская область"}' regions.json | grep -o '[0-9]*' | head -1)
echo "ID Московской области: $MOID"

echo "--- 1. должники Москвы (regionId=45, limit=15) ---"
C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH -H "Referer: https://bankrot.fedresurs.ru/bankrupts" -H "X-Requested-With: XMLHttpRequest" -o moskva-1.json -w '%{http_code}' "$B/prsnbankrupts?limit=15&offset=0&regionId=45")
echo "Москва -> HTTP $C, $(wc -c < moskva-1.json) байт"
head -c 1200 moskva-1.json
echo

echo "--- 2. большая страница (limit=100) ---"
sleep 3
C=$(curl -s -m 90 -b cookies.txt -A "$UA" $HH -H "Referer: https://bankrot.fedresurs.ru/bankrupts" -H "X-Requested-With: XMLHttpRequest" -o moskva-2.json -w '%{http_code}' "$B/prsnbankrupts?limit=100&offset=0&regionId=45")
echo "limit100 -> HTTP $C, $(wc -c < moskva-2.json) байт"
grep -o '"region":"[^"]*"' moskva-2.json | sort | uniq -c | head -5

if [ -n "$MOID" ]; then
  echo "--- 3. должники МО (regionId=$MOID, limit=15) ---"
  sleep 3
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH -H "Referer: https://bankrot.fedresurs.ru/bankrupts" -H "X-Requested-With: XMLHttpRequest" -o mo-1.json -w '%{http_code}' "$B/prsnbankrupts?limit=15&offset=0&regionId=$MOID")
  echo "МО -> HTTP $C, $(wc -c < mo-1.json) байт"
  head -c 800 mo-1.json
  echo
fi

echo "== 1172: конец =="
