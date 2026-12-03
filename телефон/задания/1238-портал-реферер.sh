#!/data/data/com.termux/files/usr/bin/bash
# 1238: ПОРТАЛ + ПРАВИЛЬНЫЙ REFERER — sfactmessages/bankruptmessages/bankruptreports.
# 1237: боевой контур ЕФРСБ на все message-маршруты дал 404 — их там нет.
# Но на ГЛАВНОМ портале (fedresurs.ru/backend) есть разделы sfactmessages,
# bankruptmessages, bankruptreports (конфиг 1231). 1217 пробовал sfactmessages
# с банкрот-Referer и ловил 403; теперь у нас рабочая схема 1223 (Referer карточки
# person + Origin портала). Пробуем по топ-3 три эндпоинта.
# Тела локально: хронп-N-E.json; в эхо — коды/размеры/счётчики. ~/ефрсб-разведка/
echo "== 1238: портал, правильный Referer =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
N=0
while IFS=";" read -r ball region dt vozr guid rest; do
  N=$((N+1))
  [ "$N" -gt 3 ] && break
  REF="https://fedresurs.ru/entity/person/$guid?code=$guid"
  E=0
  for EP in sfactmessages bankruptmessages bankruptreports; do
    E=$((E+1))
    C=$(curl -s -m 30 -o "хронп-$N-$E.json" -w "%{http_code}" \
      -H "Origin: https://fedresurs.ru" \
      -H "Referer: $REF" \
      -H "Accept: application/json, text/plain, */*" \
      -A "$UA" \
      "https://fedresurs.ru/backend/$EP?bankruptGuid=$guid&limit=50&offset=0")
    SZ=$(wc -c < "хронп-$N-$E.json")
    MSG=$(grep -o '"guid"' "хронп-$N-$E.json" | wc -l)
    if [ "$C" = "200" ] && [ "$SZ" -gt 100 ]; then M="ОТКЛИК"; else M="пусто"; fi
    echo "таргет $N, $EP: HTTP $C, $SZ байт, guid: $MSG ($M)"
    sleep 2
  done
done < <(tail -n +2 таргет-профили.csv)
echo "== 1238: конец =="
