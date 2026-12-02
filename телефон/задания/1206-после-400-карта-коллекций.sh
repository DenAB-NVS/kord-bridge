#!/data/data/com.termux/files/usr/bin/bash
# 1206: ПОСЛЕ 400 — читать ошибку сервера, собрать карту коллекций бандла, пробы searchString и bankruptGuid.
# В эхо — тексты ошибок сервера, имена маршрутов, HTTP-коды и размеры. ФИО, ИНН и guid в эхо не попадают. ~/ефрсб-разведка/
echo "== 1206: после 400 =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"

echo "-- 1: тело ошибки 400 --"
cat проба-карта-5.json 2>/dev/null
echo ""

echo "-- 2: все коллекции в бандлах --"
cat main.js all.js chunk18.js common.js 2>/dev/null | grep -oE 'url:"[a-zA-Z]+"' | sort -u | head -30

echo "-- 3: контексты searchString --"
for f in main.js all.js chunk18.js; do
  [ -s "$f" ] || continue
  grep -oE '.{40}searchString.{80}' "$f" | cut -c1-140 | sort -u | head -4
done

echo "-- 4: контексты bankruptGuid --"
for f in main.js all.js chunk18.js; do
  [ -s "$f" ] || continue
  grep -oE '.{40}bankruptGuid.{80}' "$f" | cut -c1-140 | sort -u | head -6
done

echo "-- 5: пробы по топ-1 --"
GUID=$(sort -t';' -k1,1nr таргет-скоринг.csv | head -1 | cut -d';' -f5)
INN=$(awk -F';' -v g="$GUID" '$1==g{print $3; exit}' реструктуризации.csv)
P=0
for q in "prsnbankrupts?searchString=$INN&limit=5&offset=0" "sfactmessages?bankruptGuid=$GUID&limit=5&offset=0" "factmessages?bankruptGuid=$GUID&limit=5&offset=0"; do
  P=$((P+1))
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o проба-1206-$P.json -w '%{http_code}' "$B/$q")
  K=$(grep -oE 'birthDate|"inn"|"guid"' проба-1206-$P.json 2>/dev/null | wc -l)
  echo "проба $P: HTTP $C, $(wc -c < проба-1206-$P.json) байт, ключей: $K"
  sleep 3
done
echo "== 1206: конец =="
