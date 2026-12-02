#!/data/data/com.termux/files/usr/bin/bash
# 1217: КАРТОЧКА ПОРТАЛА — https://fedresurs.ru/persons/<guid> для топ-1.
# 1: страница карточки портала — метки даты рождения, СНИЛС, имущества, квартиры.
# 2: две пробы API портала по тому же guid.
# В эхо — HTTP-коды, размеры, счётчики меток. ФИО, СНИЛС, ИНН, guid в эхо не попадают. ~/ефрсб-разведка/
echo "== 1217: карточка портала =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"

GUID=$(sort -t';' -k1,1nr таргет-скоринг.csv | head -1 | cut -d';' -f5)

echo "-- 1: страница карточки --"
C=$(curl -s -m 60 -b cookies.txt -A "$UA" -H "Accept: text/html,application/xhtml+xml" -H "Accept-Language: ru-RU,ru;q=0.9" -o портал-карта-1.html -w '%{http_code}' "https://fedresurs.ru/persons/$GUID")
echo "карточка: HTTP $C, $(wc -c < портал-карта-1.html) байт"
for s in "ата рождения" "СНИЛС" "муществ" "квартир"; do
  N=$(grep -o "$s" портал-карта-1.html 2>/dev/null | wc -l)
  echo "$s: $N"
done

echo "-- 2: пробы API портала --"
P=0
for q in "https://fedresurs.ru/backend/persons/$GUID" "https://fedresurs.ru/backend/sfactmessages?bankruptGuid=$GUID&limit=5&offset=0"; do
  P=$((P+1))
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o портал-проба-$P.json -w '%{http_code}' "$q")
  echo "проба $P: HTTP $C, $(wc -c < портал-проба-$P.json) байт"
  sleep 3
done
echo "== 1217: конец =="
