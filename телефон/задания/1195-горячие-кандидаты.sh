#!/data/data/com.termux/files/usr/bin/bash
# 1195: ГОРЯЧАЯ ОДИННАДЦАТКА — свежие CitizenAssetsDisposal за 14 дней (Москва+МО).
# 1) горячие.csv с датами и ссылками на страницы ЕФРСБ (поиск по ИНН);
# 2) разведка эндпоинта карточки должника по guid (3 кандидата, только коды/размеры).
# Только чтение. Личные данные — только локально. ~/ефрсб-разведка/.
echo "== 1195: горячая одиннадцатка =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"

echo "--- 1. горячие (реализация имущества, свежие) ---"
awk -F';' '$4=="CitizenAssetsDisposal"' кандидаты-свежие.csv > горячие.csv
echo "всего горячих: $(wc -l < горячие.csv)"
echo "даты публикаций:"
cut -d';' -f5 горячие.csv | head -12

echo "--- 2. ссылки на страницы ЕФРСБ (по ИНН) ---"
while IFS=';' read -r G F I K D; do
  [ -n "$I" ] && echo "https://bankrot.fedresurs.ru/bankrupts?searchString=$I"
done < горячие.csv > горячие-ссылки.txt
echo "ссылок: $(wc -l < горячие-ссылки.txt)"

echo "--- 3. разведка карточки по guid (первый кандидат) ---"
G1=$(head -1 горячие.csv | cut -d';' -f1)
echo "guid: ${G1:-нет}"
if [ -n "$G1" ]; then
  C=""
  for EP in "prsnbankrupts/$G1" "bankrupts/$G1" "bankrupt/$G1"; do
    C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o card.json -w '%{http_code}' "$B/$EP")
    echo "/$EP -> HTTP $C, $(wc -c < card.json) байт"
    [ "$C" = "200" ] && break
    sleep 3
  done
  if [ "$C" = "200" ]; then
    echo "поля карточки (образец):"
    tr '{' '\n' < card.json | head -3 | cut -c1-200
  fi
fi

echo "== 1195: конец =="
