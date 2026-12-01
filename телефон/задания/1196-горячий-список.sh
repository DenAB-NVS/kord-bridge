#!/data/data/com.termux/files/usr/bin/bash
# 1196: ГОРЯЧИЙ СПИСОК + ЭНДПОИНТ КАРТОЧКИ из уже скачанных JS (без новых обходов).
# 1) ранжирование 11 горячих по свежести; 2) греп JS-артефактов на пути /backend/;
# 3) до 5 проб карточки по guid (пути, похожие на карточку должника).
# Только чтение. ~/ефрсб-разведка/.
echo "== 1196: горячий список + карточка =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "--- 1. горячие по свежести ---"
sort -t';' -k5,5r горячие.csv -o горячие-ранг.csv
echo "самые свежие даты:"
cut -d';' -f5 горячие-ранг.csv | head -5
D7=$(date -d "7 days ago" +%F 2>/dev/null || date -v-7d +%F)
echo "совсем свежих (последние 7 дней, с $D7): $(awk -F';' -v d7="$D7" 'substr($5,1,10)>=d7' горячие.csv | wc -l)"

echo "--- 2. пути /backend/ из сохранённых JS ---"
grep -ohE '/backend/[A-Za-z0-9/_-]+' *.js 2>/dev/null | sort -u | head -30

echo "--- 3. пробы карточки (пути про должников, до 5) ---"
G1=$(head -1 горячие.csv | cut -d';' -f1)
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"
N=0
for EP in $(grep -ohE '/backend/[A-Za-z0-9/_-]+' *.js 2>/dev/null | grep -viE 'messages|reference|sfact' | sort -u | head -5); do
  U="https://bankrot.fedresurs.ru$EP/$G1"
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o card2.json -w '%{http_code}' "$U")
  echo "$EP/{guid} -> HTTP $C, $(wc -c < card2.json) байт"
  N=$((N+1))
  [ "$C" = "200" ] && break
  sleep 3
done
if [ "$C" = "200" ]; then
  echo "поля карточки:"
  tr '{' '\n' < card2.json | head -3 | cut -c1-200
fi
echo "проб сделано: $N"
echo "== 1196: конец =="
