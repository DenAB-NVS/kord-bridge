#!/data/data/com.termux/files/usr/bin/bash
# 1193: ФИКС СБОРЩИКА — дедуп сломался на пустом seen.txt (awk NR==FNR при пустом первом файле),
# поля записи реальные (guid/fio/inn/code/date), полный список типов «амерении» без «преднамеренного».
# Переразбор уже скачанных страниц — к серверу одна контрольная проба. Только чтение. ~/ефрсб-разведка/.
echo "== 1193: фикс сборщика =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "--- 1. все типы со словом «амерении» (без преднамеренного) ---"
tr '{' '\n' < tipy.json 2>/dev/null | grep 'амерении' | grep -v 'реднамер' | sed 's/^[[:space:]]*//'
echo "(если пусто — других совпадений в справочнике нет)"

echo "--- 2. порядок дат в выдаче (свежие сверху?) ---"
for RN in москва мо; do
  for PG in 0 1; do
    F="сб-$RN-$PG.json"
    [ -f "$F" ] || continue
    echo "$RN стр.$PG: первая $(grep -o '"date":"[^"]*"' "$F" | head -1) / последняя $(grep -o '"date":"[^"]*"' "$F" | tail -1)"
  done
done

echo "--- 3. контрольная проба фильтра по дате ---"
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"
D1=$(date -d "14 days ago" +%F 2>/dev/null || date -v-14d +%F)
C=$(curl -s -m 90 -b cookies.txt -A "$UA" $HH $RF -o probe-date.json -w '%{http_code}' "$B/prsnbankrupts?limit=100&offset=0&regionId=45&dateFrom=$D1")
echo "dateFrom=$D1 -> HTTP $C, $(wc -c < probe-date.json) байт, $(grep -o '"total":[0-9]*' probe-date.json | head -1)"
echo "даты в пробе: $(grep -o '"date":"[^"]*"' probe-date.json | head -3 | tr '\n' ' ')"

echo "--- 4. CSV из сохранённых страниц (правильные поля) ---"
: > сб-raw.csv
cat сб-москва-0.json сб-москва-1.json сб-мо-0.json сб-мо-1.json 2>/dev/null | tr '{' '\n' | grep '"guid"' | while IFS= read -r L; do
  G=$(printf '%s' "$L" | sed -n 's/.*"guid":"\([^"]*\)".*/\1/p' | head -1)
  F=$(printf '%s' "$L" | sed -n 's/.*"fio":"\([^"]*\)".*/\1/p' | head -1)
  I=$(printf '%s' "$L" | sed -n 's/.*"inn":"\([^"]*\)".*/\1/p' | head -1)
  K=$(printf '%s' "$L" | sed -n 's/.*"code":"\([^"]*\)".*/\1/p' | head -1)
  D=$(printf '%s' "$L" | sed -n 's/.*"date":"\([^"]*\)".*/\1/p' | head -1)
  [ -n "$G" ] && echo "$G;$F;$I;$K;$D"
done >> сб-raw.csv
sort -u сб-raw.csv -o сб-raw.csv
echo "всего записей: $(wc -l < сб-raw.csv)"

echo "--- 5. дедуп (исправленный) ---"
[ -s seen.txt ] || echo "плейсхолдер" > seen.txt
awk -F';' 'FILENAME==ARGV[1]{seen[$1];next} !($1 in seen)' seen.txt сб-raw.csv | grep -v '^плейсхолдер' > сб-new.csv
NEW=$(wc -l < сб-new.csv)
cat сб-new.csv >> база-должников.csv
cut -d';' -f1 сб-new.csv >> seen.txt
sort -u seen.txt -o seen.txt
echo "новых в базе: $NEW; база всего: $(wc -l < база-должников.csv)"

echo "--- 6. распределение по статусам (code) ---"
cut -d';' -f4 база-должников.csv | grep -v '^$' | sort | uniq -c | sort -rn | head -8

echo "== 1193: конец =="
