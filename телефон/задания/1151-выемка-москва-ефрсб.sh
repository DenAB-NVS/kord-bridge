#!/data/data/com.termux/files/usr/bin/bash
# 1151: ВЫЕМКА ОБРАТНОГО МАРШРУТА — ЕФРСБ, физлица Москвы и МО (гео инвестора).
# Цель: страница должников -> физлица -> фильтр по адресу (Москв*) -> статусы.
# Плюс разведка пагинации: какие URL-параметры двигают список («Загрузить еще»).
# Только чтение. В дом не пишет. Артефакты: ~/ефрсб-разведка/ (общая с 1150).
# Откат: rm -rf ~/ефрсб-разведка.
echo "== 1151: ЕФРСБ — Москва и МО =="

W="$HOME/ефрсб-разведка"
mkdir -p "$W"; cd "$W" || exit 1
UA="Mozilla/5.0 (Android 11; Termux)"
BASE="https://bankrot.fedresurs.ru/bankrupts"

echo "--- 1. базовая страница ---"
curl -s -m 90 -A "$UA" -o p1.html "$BASE"
echo "p1.html: $(wc -c < p1.html) байт"
if [ ! -s p1.html ]; then
  echo "страница пуста — стоп"
  echo "== 1151: конец =="
  exit 0
fi

echo "--- 2. разведка пагинации (URL-параметры) ---"
for Q in "?offset=25" "?page=2" "?skip=25" "?limit=50&offset=25"; do
  F="pg$(echo "$Q" | tr -dc '0-9a-zA-Z' | cut -c1-10).html"
  sleep 2
  curl -s -m 90 -A "$UA" -o "$F" "$BASE$Q"
  if [ ! -s "$F" ]; then
    echo "$Q -> пусто"
  elif cmp -s p1.html "$F"; then
    echo "$Q -> та же страница (параметр мёртв)"
  else
    echo "$Q -> ДРУГАЯ страница: $(wc -c < "$F") байт, СНИЛС в ней: $(sed 's/<[^>]*>/\n/g' "$F" | grep -c 'СНИЛС') — параметр живой"
  fi
done

echo "--- 3. разведка API (только код ответа) ---"
C1=$(curl -s -o /dev/null -w '%{http_code}' -m 45 -A "$UA" -H "Content-Type: application/json" -d '{"limit":25,"offset":25}' "$BASE")
echo "POST $BASE {limit,offset} -> HTTP $C1"

echo "--- 4. физлица Москвы и МО (со страницы p1) ---"
sed 's/<[^>]*>/\n/g' p1.html | sed 's/&nbsp;/ /g' | grep -v '^[[:space:]]*$' > tekst.txt
awk 'BEGIN { RS="Вся информация" }
/СНИЛС/ && /Москв/ {
  n = split($0, L, "\n"); fio=""; inn=""; sn=""; st=""; dt=""; delo=""; si=0
  for (i=1; i<=n; i++) {
    t=L[i]; gsub(/^[ \t]+|[ \t\r]+$/, "", t)
    if (t=="") continue
    if (fio=="") { fio=t; continue }
    if (t ~ /^ИНН /) { sub(/^ИНН /, "", t); inn=t }
    if (t ~ /^СНИЛС /) { sub(/^СНИЛС /, "", t); sn=t; si=i }
    if (t ~ /^[0-9][0-9]\.[0-9][0-9]\.[0-9][0-9][0-9][0-9]$/ && dt=="") dt=t
    if (t ~ /^А[0-9][0-9]-[0-9]+\/[0-9][0-9][0-9][0-9]$/) delo=t
  }
  for (j=si+1; j<=n; j++) {
    t=L[j]; gsub(/^[ \t]+|[ \t\r]+$/, "", t)
    if (t=="" || t=="нет данных") continue
    st=t; break
  }
  if (st=="") st="нет данных"
  print fio ";" inn ";" sn ";" st ";" dt ";" delo
}' tekst.txt > moskva.csv
echo "физлиц Москвы/МО на p1: $(wc -l < moskva.csv)"
cat moskva.csv

echo "--- 5. статусы по Москве/МО ---"
for S in "Реализация имущества" "Реструктуризация долгов" "Производство по делу завершено" "Внесудебное банкротство"; do
  echo "«$S»: $(grep -c "$S" moskva.csv)"
done

echo "--- 6. сообщения (намерения) ---"
sleep 2
C2=$(curl -s -o /dev/null -w '%{http_code}' -m 45 -A "$UA" "https://bankrot.fedresurs.ru/messages")
echo "GET /messages -> HTTP $C2"

echo "== 1151: конец =="
