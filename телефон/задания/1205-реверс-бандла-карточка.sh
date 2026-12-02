#!/data/data/com.termux/files/usr/bin/bash
# 1205: РЕВЕРС БАНДЛА + ПРОБА КАРТОЧКИ — найти реальный маршрут карточки должника ЕФРСБ.
# Часть 1 (локально, без сети): контексты prsnbankrupt в JS-бандлах — как фронт строит URL.
# Часть 2 (сеть, только GET): пробы кандидатов маршрута карточки по guid топ-1 из таргет-скоринг.csv.
# В эхо — контексты кода, HTTP-коды и размеры. ФИО, ИНН и guid в эхо не попадают. ~/ефрсб-разведка/
echo "== 1205: реверс бандла, карточка =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"

echo "-- 1: контексты prsnbankrupt в бандлах --"
for f in main.js all.js chunk18.js common.js; do
  [ -s "$f" ] || continue
  echo "[$f]"
  grep -oE '.{40}[Pp]rsnbankrupt.{80}' "$f" | cut -c1-140 | sort -u | head -5
done

echo "-- 2: все backend-маршруты в бандлах --"
cat main.js all.js chunk18.js common.js 2>/dev/null | grep -oE '"/[a-zA-Z0-9_/.-]{3,60}"' | tr -d '"' | grep -E '^/(backend|api)/' | sort -u | head -30

echo "-- 3: пробы маршрута карточки (топ-1 таргет) --"
GUID=$(sort -t';' -k1,1nr таргет-скоринг.csv | head -1 | cut -d';' -f5)
P=0
for path in "prsnbankrupts/$GUID" "persons/$GUID" "bankrupts/$GUID" "prsnbankrupts/$GUID/publications" "prsnbankrupts?guid=$GUID"; do
  P=$((P+1))
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o проба-карта-$P.json -w '%{http_code}' "$B/$path")
  K=$(grep -oE 'birthDate|"inn"|"guid"' проба-карта-$P.json 2>/dev/null | wc -l)
  echo "проба $P: HTTP $C, $(wc -c < проба-карта-$P.json) байт, ключей карточки: $K"
  sleep 3
done
echo "== 1205: конец =="
