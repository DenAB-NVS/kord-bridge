#!/data/data/com.termux/files/usr/bin/bash
# 1161: ГИС Торги — фасеты (справочники типов/категорий), проверка региона и тип 229-ФЗ/127-ФЗ.
# moskva.json и mo.json от задания 1160 лежат в ~/ефрсб-разведка/.
# Только чтение. SSL: сертификаты УЦ Минцифры — идём с -k (чтение публичных данных).
echo "== 1161: фасеты и типы торгов =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
API="https://torgi.gov.ru/new/api/public/lotcards/search"
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

echo "--- 1. фасеты из moskva.json (справочники и счётчики) ---"
tail -c 4500 moskva.json
echo

echo "--- 2. проверка региона в московской выдаче ---"
sed 's/{"id"/\n{"id"/g' moskva.json > recs.txt
R=$(grep -c '"lotNumber"' recs.txt)
M=$(grep -c 'Москв' recs.txt)
echo "лотов в выдаче: $R, из них с «Москв» в карточке: $M"

echo "--- 3. тип 229FZ (имущество должников), Москва ---"
curl -sk -m 60 -G "$API" --data-urlencode "dynSubjRF=77" --data-urlencode "biddType=229FZ" --data-urlencode "byFirstVersion=true" --data-urlencode "withFacets=false" --data-urlencode "size=5" --data-urlencode "sort=firstVersionPublicationDate,desc" -H "User-Agent: $UA" -H "Accept: application/json" -o d229.json
echo "d229.json: $(wc -c < d229.json) байт"
head -c 2500 d229.json
echo

echo "--- 4. тип 127FZ (банкротное имущество), Москва ---"
curl -sk -m 60 -G "$API" --data-urlencode "dynSubjRF=77" --data-urlencode "biddType=127FZ" --data-urlencode "byFirstVersion=true" --data-urlencode "withFacets=false" --data-urlencode "size=5" --data-urlencode "sort=firstVersionPublicationDate,desc" -H "User-Agent: $UA" -H "Accept: application/json" -o d127.json
echo "d127.json: $(wc -c < d127.json) байт"
head -c 1500 d127.json
echo

echo "== 1161: конец =="
