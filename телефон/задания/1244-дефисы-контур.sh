#!/data/data/com.termux/files/usr/bin/bash
# 1244: БАНКРОТ-КОНТУР, ДЕФИСНЫЕ МАРШРУТЫ.
# 1243: на портале biddings ответил 200 (пустой, но ЖИВОЙ) — дефисные
# маршруты верны; message-ленты на портале 404, они живут на ЕФРСБ.
# В банкротном контуре (1237) пробовали только бездефисные имена —
# дефисные (bankruptcy-messages, sfact-messages) там не пробовали НИ РАЗУ.
# Схема 1194: Referer /bankrupts, X-Requested-With, cookies, UA.
# Тела локально: лентб-1..4.json; в эхо — коды/размеры/счётчики.
echo "== 1244: банкрот-контур, дефисные =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

GUID=$(tail -n +2 таргет-профили.csv | head -1 | cut -d';' -f5)
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
E=0
for EP in bankruptcy-messages sfact-messages bankruptcy-reports biddings; do
  E=$((E+1))
  C=$(curl -s -m 30 -o "лентб-$E.json" -w "%{http_code}" \
    -H "Origin: https://bankrot.fedresurs.ru" \
    -H "Referer: https://bankrot.fedresurs.ru/bankrupts" \
    -H "X-Requested-With: XMLHttpRequest" \
    -H "Accept: application/json, text/plain, */*" \
    -A "$UA" -c jar-б.txt -b jar-б.txt \
    "https://bankrot.fedresurs.ru/backend/$EP?bankruptGuid=$GUID&limit=50&offset=0")
  SZ=$(wc -c < "лентб-$E.json")
  MSG=$(grep -o '"guid"' "лентб-$E.json" | wc -l)
  if [ "$C" = "200" ] && [ "$SZ" -gt 100 ]; then M="ОТКЛИК"; else M="пусто"; fi
  echo "$EP: HTTP $C, $SZ байт, guid: $MSG ($M)"
  sleep 2
done
echo "== 1244: конец =="
