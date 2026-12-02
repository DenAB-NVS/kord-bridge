#!/data/data/com.termux/files/usr/bin/bash
# 1207: ЧТО УЖЕ СОБРАНО + правильные параметры поиска.
# 1-2: все имена полей одной записи из сб-москва-full.json и сб-мо-full.json (только ключи, без значений).
# 3: живость канала (regionId=45, limit=1).
# 4: пробы параметров по топ-1: guid с limit; searchString по ФИО — как ищет сам сайт.
# В эхо — имена полей, HTTP-коды, размеры, счётчики. ФИО, ИНН, guid и значения полей в эхо не попадают. ~/ефрсб-разведка/
echo "== 1207: что уже собрано =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"

echo "-- 1: ключи записи (москва) --"
tr '{' '\n' < сб-москва-full.json | grep '"guid"' | head -1 | grep -oE '"[a-zA-Z]+":' | sort -u | tr '\n' ' '
echo ""
echo "-- 2: ключи записи (мо) --"
tr '{' '\n' < сб-мо-full.json | grep '"guid"' | head -1 | grep -oE '"[a-zA-Z]+":' | sort -u | tr '\n' ' '
echo ""
echo "-- 3: живость канала --"
C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o proba-kanal.json -w '%{http_code}' "$B/prsnbankrupts?limit=1&offset=0&regionId=45")
echo "канал: HTTP $C, $(wc -c < proba-kanal.json) байт"
sleep 3
echo "-- 4: пробы параметров (топ-1) --"
GUID=$(sort -t';' -k1,1nr таргет-скоринг.csv | head -1 | cut -d';' -f5)
FIO=$(awk -F';' -v g="$GUID" '$1==g{print $2; exit}' реструктуризации.csv)
C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o проба-1207-1.json -w '%{http_code}' "$B/prsnbankrupts?limit=15&offset=0&guid=$GUID")
K=$(grep -oE 'birthDate|"inn"|"guid"' проба-1207-1.json 2>/dev/null | wc -l)
echo "проба guid+limit: HTTP $C, $(wc -c < проба-1207-1.json) байт, ключей: $K"
sleep 3
C=$(curl -s -m 60 -G -b cookies.txt -A "$UA" $HH $RF -o проба-1207-2.json -w '%{http_code}' --data-urlencode "searchString=$FIO" --data-urlencode "limit=15" --data-urlencode "offset=0" "$B/prsnbankrupts")
R=$(grep -c '"guid"' проба-1207-2.json 2>/dev/null)
echo "проба фио: HTTP $C, $(wc -c < проба-1207-2.json) байт, записей: $R"
echo "== 1207: конец =="
