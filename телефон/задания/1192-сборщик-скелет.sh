#!/data/data/com.termux/files/usr/bin/bash
# 1192: КОД ТИПА «О НАМЕРЕНИИ» + СКЕЛЕТ СБОРЩИКА prsnbankrupts (Москва+МО, живой бэкенд 1172).
# Решение по вектору: демо (1191) — витрина формата, объём тестовый. Объём берём с prsnbankrupts.
# Скрипт пригоден для ежедневного запуска: дедуп по guid, в базу падают только новые.
# Только чтение. В эхо — счётчики и имена полей, не данные. Артефакты: ~/ефрсб-разведка/.
echo "== 1192: код типа + сборщик =="

W="$HOME/ефрсб-разведка"
mkdir -p "$W"; cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"

echo "--- 1. код типа «о намерении» из tipy.json ---"
TY=$(tr '{' '\n' < tipy.json 2>/dev/null | grep 'амерении' | sed -n 's/.*"code"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
echo "код: ${TY:-не найден}"
if [ -n "$TY" ]; then
  R=$(curl -s -m 45 -X POST "https://bank-publications-demo.fedresurs.ru/v1/auth" -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
  T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
  if [ -n "$T" ]; then
    D2=$(date +%F)
    D1=$(date -d "14 days ago" +%F 2>/dev/null || date -v-14d +%F)
    C=$(curl -s -m 60 -H "Authorization: Bearer $T" -o nam2.json -w '%{http_code}' "https://bank-publications-demo.fedresurs.ru/v1/messages?type=$TY&datePublishBegin=gte:$D1&datePublishEnd=lte:$D2&limit=5&offset=0")
    echo "намерение -> HTTP $C, $(wc -c < nam2.json) байт, $(grep -o '"total":[0-9]*' nam2.json)"
  else
    echo "токен демо не получен"
  fi
fi

echo "--- 2. сборщик prsnbankrupts ---"
MOID=$(grep -o '{"id":[0-9]*,"name":"Московская область"}' regions.json 2>/dev/null | grep -o '[0-9]*' | head -1)
echo "МО id: ${MOID:-нет}"
touch seen.txt база-должников.csv

collect() {
  RID=$1; RN=$2
  for PG in 0 1; do
    OFF=$((PG*100))
    F="сб-$RN-$PG.json"
    C=$(curl -s -m 90 -b cookies.txt -A "$UA" $HH $RF -o "$F" -w '%{http_code}' "$B/prsnbankrupts?limit=100&offset=$OFF&regionId=$RID")
    echo "$RN стр.$PG -> HTTP $C, $(wc -c < "$F") байт, $(grep -o '"total":[0-9]*' "$F" | head -1)"
    sleep 3
  done
  cat "сб-$RN-0.json" "сб-$RN-1.json" 2>/dev/null | tr '{' '\n' | grep '"guid"' >> сб-items.txt
}

: > сб-items.txt
collect 45 москва
[ -n "$MOID" ] && collect "$MOID" мо

echo "--- 3. структура записи (имена полей) ---"
head -1 сб-items.txt | grep -oE '"[a-zA-Z]+":' | sort -u | tr '\n' ' '; echo

echo "--- 4. CSV + дедуп ---"
: > сб-raw.csv
while IFS= read -r L; do
  G=$(printf '%s' "$L" | sed -n 's/.*"guid":"\([^"]*\)".*/\1/p' | head -1)
  N=$(printf '%s' "$L" | sed -n 's/.*"name":"\([^"]*\)".*/\1/p' | head -1)
  BD=$(printf '%s' "$L" | sed -n 's/.*"birthDate":"\([^"]*\)".*/\1/p' | head -1)
  PD=$(printf '%s' "$L" | sed -n 's/.*"publishDate":"\([^"]*\)".*/\1/p' | head -1)
  [ -z "$PD" ] && PD=$(printf '%s' "$L" | sed -n 's/.*"datePublish":"\([^"]*\)".*/\1/p' | head -1)
  [ -n "$G" ] && echo "$G;$N;$BD;$PD"
done < сб-items.txt >> сб-raw.csv
sort -u сб-raw.csv -o сб-raw.csv
awk -F';' 'NR==FNR{seen[$1];next} !($1 in seen)' seen.txt сб-raw.csv > сб-new.csv
NEW=$(wc -l < сб-new.csv)
cat сб-new.csv >> база-должников.csv
cut -d';' -f1 сб-new.csv >> seen.txt
sort -u seen.txt -o seen.txt
echo "всего записей: $(wc -l < сб-raw.csv); новых в базе: $NEW; база всего: $(wc -l < база-должников.csv)"

echo "== 1192: конец =="
