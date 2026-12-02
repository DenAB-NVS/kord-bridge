#!/data/data/com.termux/files/usr/bin/bash
# 1230: ПАРАМЕТР В ПУТИ — /backend/sfactmessages/<K>.
# 1229 нашёл шаблон в бандле: /${fedresursPaths.sfactmessages.url}/${K} —
# параметр идёт ПУТЁМ, а не query-строкой. 1227 бил query — потому 404.
# Шаг 1: широкий контекст в бандле — что такое K (публичный код сайта).
# Шаг 2: проба /backend/sfactmessages/<guid> по топ-3 с Referer карточки.
# Ответы локально в sfact2-N.json; в эхо — коды/размеры и фрагменты кода сайта.
# ~/ефрсб-разведка/
echo "== 1230: параметр в пути =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- широкий контекст sfactmessages в бандле --"
grep -oE '.{120}sfactmessages.{120}' портал-main.js | head -5
echo "-- идентификаторы со Sfact --"
grep -oE '[a-zA-Z]*[Ss]fact[a-zA-Z]*' портал-main.js | sort -u | head -20

UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
N=0
while IFS=";" read -r ball region dt vozr guid rest; do
  N=$((N+1))
  [ "$N" -gt 3 ] && break
  REF="https://fedresurs.ru/entity/person/$guid?code=$guid"
  CODE=$(curl -s -m 20 -o "sfact2-$N.json" -w "%{http_code}" \
    -H "Origin: https://fedresurs.ru" \
    -H "Referer: $REF" \
    -H "Accept: application/json, text/plain, */*" \
    -A "$UA" \
    "https://fedresurs.ru/backend/sfactmessages/$guid")
  SZ=$(wc -c < "sfact2-$N.json")
  if [ "$CODE" = "200" ] && [ "$SZ" -gt 100 ]; then M="ОТКЛИК"; else M="пусто"; fi
  echo "таргет $N: HTTP $CODE, $SZ байт ($M)"
done < <(tail -n +2 таргет-профили.csv)
echo "== 1230: конец =="
