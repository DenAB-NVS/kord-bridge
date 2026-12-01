#!/data/data/com.termux/files/usr/bin/bash
# 1194: ПОЛНЫЙ СБОР — до 6 страниц на регион (Москва+МО), локальный фильтр свежести за 14 дней.
# dateFrom на сервере не работает, сортировки нет (1193) — свежесть режем по полю date локально.
# Дедуп по guid работает (1193). Пауза 3 сек. В эхо — счётчики, не данные. ~/ефрсб-разведка/.
echo "== 1194: полный сбор и свежесть =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"
MOID=$(grep -o '{"id":[0-9]*,"name":"Московская область"}' regions.json 2>/dev/null | grep -o '[0-9]*' | head -1)
D2=$(date +%F)
D1=$(date -d "14 days ago" +%F 2>/dev/null || date -v-14d +%F)
echo "период свежести: $D1..$D2; МО id: ${MOID:-нет}"

collect() {
  RID=$1; RN=$2
  : > сб-$RN-full.json
  for PG in 0 1 2 3 4 5; do
    OFF=$((PG*100))
    C=$(curl -s -m 90 -b cookies.txt -A "$UA" $HH $RF -o pg.json -w '%{http_code}' "$B/prsnbankrupts?limit=100&offset=$OFF&regionId=$RID")
    SZ=$(wc -c < pg.json)
    echo "$RN стр.$PG -> HTTP $C, $SZ байт"
    [ "$C" != "200" ] && break
    grep -c '"guid"' pg.json | grep -q '^0$' && break
    cat pg.json >> сб-$RN-full.json
    sleep 3
  done
}
collect 45 москва
[ -n "$MOID" ] && collect "$MOID" мо

echo "--- CSV всех ---"
: > сб-raw.csv
cat сб-москва-full.json сб-мо-full.json 2>/dev/null | tr '{' '\n' | grep '"guid"' | while IFS= read -r L; do
  G=$(printf '%s' "$L" | sed -n 's/.*"guid":"\([^"]*\)".*/\1/p' | head -1)
  F=$(printf '%s' "$L" | sed -n 's/.*"fio":"\([^"]*\)".*/\1/p' | head -1)
  I=$(printf '%s' "$L" | sed -n 's/.*"inn":"\([^"]*\)".*/\1/p' | head -1)
  K=$(printf '%s' "$L" | sed -n 's/.*"code":"\([^"]*\)".*/\1/p' | head -1)
  D=$(printf '%s' "$L" | sed -n 's/.*"date":"\([^"]*\)".*/\1/p' | head -1)
  [ -n "$G" ] && echo "$G;$F;$I;$K;$D"
done >> сб-raw.csv
sort -u сб-raw.csv -o сб-raw.csv
echo "всего записей: $(wc -l < сб-raw.csv)"

echo "--- дедуп ---"
[ -s seen.txt ] || echo "плейсхолдер" > seen.txt
awk -F';' 'FILENAME==ARGV[1]{seen[$1];next} !($1 in seen)' seen.txt сб-raw.csv | grep -v '^плейсхолдер' > сб-new.csv
NEW=$(wc -l < сб-new.csv)
cat сб-new.csv >> база-должников.csv
cut -d';' -f1 сб-new.csv >> seen.txt
sort -u seen.txt -o seen.txt
echo "новых в базе: $NEW; база всего: $(wc -l < база-должников.csv)"

echo "--- свежие за 14 дней (кандидаты) ---"
awk -F';' -v d1="$D1" 'substr($5,1,10)>=d1' база-должников.csv > кандидаты-свежие.csv
echo "свежих: $(wc -l < кандидаты-свежие.csv)"
echo "по статусам:"
cut -d';' -f4 кандидаты-свежие.csv | grep -v '^$' | sort | uniq -c | sort -rn
echo "горячих с реализацией имущества: $(awk -F';' '$4=="CitizenAssetsDisposal"' кандидаты-свежие.csv | wc -l)"

echo "== 1194: конец =="
