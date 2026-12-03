#!/data/data/com.termux/files/usr/bin/bash
# 1243: BANKRUPTCY-MESSAGES — РЕАЛЬНЫЙ МАРШРУТ ЛЕНТЫ.
# 1242: карта backendUrl расшифрована: секция bankruptmessages ходит на
# /backend/bankruptcy-messages (мы пробовали 'bankruptmessages' — фронтовый
# url, а не API!). Также sfact-messages, bankruptcy-reports, biddings.
# (1) Локально: контексты bankruptcy-messages в main2 — код сервиса с
# параметрами запроса. (2) Сеть: пробы по топ-1 с рабочей схемой 1223.
# Тела локально; в эхо — коды/размеры/счётчики. ~/ефрсб-разведка/
echo "== 1243: bankruptcy-messages =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- контексты bankruptcy-messages в main2 --"
grep -oE '.{60}bankruptcy-messages.{140}' портал-main2.js | head -8

echo "-- пробы по топ-1 --"
GUID=$(tail -n +2 таргет-профили.csv | head -1 | cut -d';' -f5)
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
E=0
for EP in bankruptcy-messages sfact-messages bankruptcy-reports biddings; do
  E=$((E+1))
  C=$(curl -s -m 30 -o "лент-$E.json" -w "%{http_code}" \
    -H "Origin: https://fedresurs.ru" \
    -H "Referer: https://fedresurs.ru/entity/person/$GUID?code=$GUID" \
    -H "Accept: application/json, text/plain, */*" \
    -A "$UA" \
    "https://fedresurs.ru/backend/$EP?bankruptGuid=$GUID&limit=50&offset=0")
  SZ=$(wc -c < "лент-$E.json")
  MSG=$(grep -o '"guid"' "лент-$E.json" | wc -l)
  if [ "$C" = "200" ] && [ "$SZ" -gt 100 ]; then M="ОТКЛИК"; else M="пусто"; fi
  echo "$EP: HTTP $C, $SZ байт, guid: $MSG ($M)"
  sleep 2
done
echo "== 1243: конец =="
