#!/data/data/com.termux/files/usr/bin/bash
# 1223: МАССОВОЕ ОБОГАЩЕНИЕ ЧЕРЕЗ ПОРТАЛ /backend/persons.
# По каждому таргету из таргет-скоринг.csv (guid — поле 5) зовём /backend/persons/<guid>
# с родным Referer и пишем в локальный портал-обогащение.csv: guid;inn;snils;birthdate;birthplace;address.
# Файл личный — в эхо не идёт. В эхо только счётчики: таргетов, 200, ошибок. ~/ефрсб-разведка/
echo "== 1223: массовое обогащение через портал =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"

TMP=$(mktemp)
sort -t';' -k1,1nr таргет-скоринг.csv > "$TMP"
TOTAL=$(wc -l < "$TMP")
OK=0
ERR=0
OUT=портал-обогащение.csv
echo "guid;inn;snils;birthdate;birthplace;address" > "$OUT"
while IFS=';' read -r f1 f2 f3 f4 guid rest; do
  C=$(curl -s -m 30 -b cookies.txt -A "$UA" $HH -H "Referer: https://fedresurs.ru/persons/$guid" -H "Origin: https://fedresurs.ru" -H "X-Requested-With: XMLHttpRequest" -o tmp-person.json -w '%{http_code}' "https://fedresurs.ru/backend/persons/$guid")
  if [ "$C" = "200" ]; then
    OK=$((OK+1))
    INN=$(grep -oE '"inn":"[^"]*"' tmp-person.json | cut -d'"' -f4)
    SN=$(grep -oE '"snils":"[^"]*"' tmp-person.json | cut -d'"' -f4)
    BD=$(grep -oE '"birthdateBankruptcy":"[^"]*"' tmp-person.json | cut -d'"' -f4)
    BP=$(grep -oE '"birthplaceBankruptcy":"[^"]*"' tmp-person.json | cut -d'"' -f4)
    AD=$(grep -oE '"address":"[^"]*"' tmp-person.json | cut -d'"' -f4)
    echo "$guid;$INN;$SN;$BD;$BP;$AD" >> "$OUT"
  else
    ERR=$((ERR+1))
  fi
  sleep 3
done < "$TMP"
rm -f "$TMP" tmp-person.json
echo "таргетов: $TOTAL, ok: $OK, ошибок: $ERR"
echo "строк в портал-обогащение.csv: $(( $(wc -l < "$OUT") - 1 ))"
echo "== 1223: конец =="
