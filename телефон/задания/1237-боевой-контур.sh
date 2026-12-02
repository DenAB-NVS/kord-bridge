#!/data/data/com.termux/files/usr/bin/bash
# 1237: БОЕВОЙ КОНТУР — sfactmessages?bankruptGuid=<guid> по топ-3 + старые отчёты.
# Демо-API (1236) пуст по нашим таргетам. Боевой контур bankrot.fedresurs.ru/backend
# работает со схемой 1194 (cookies + Referer /bankrupts + X-Requested-With).
# Если sfactmessages ответит — хронология в руках; если нет — читаем отчёты 1185/1188.
# Тела локально (хронб-N.json); в эхо — коды, размеры, счётчики. ~/ефрсб-разведка/
echo "== 1237: боевой контур =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"

N=0
while IFS=";" read -r ball region dt vozr guid rest; do
  N=$((N+1))
  [ "$N" -gt 3 ] && break
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o "хронб-$N.json" -w "%{http_code}" \
    "$B/sfactmessages?bankruptGuid=$guid&limit=50&offset=0")
  SZ=$(wc -c < "хронб-$N.json")
  MSG=$(grep -o '"guid"' "хронб-$N.json" | wc -l)
  echo "таргет $N: HTTP $C, $SZ байт, guid-вхождений: $MSG"
  sleep 3
done < <(tail -n +2 таргет-профили.csv)

echo "-- если пусто: старые отчёты разведки --"
grep -hE '\-> HTTP' ~/kord-echo/локально/ефрсб-разведка-сообщений-*.md 2>/dev/null | tail -15
grep -hE '^(GET|POST) ' ~/kord-echo/локально/ефрсб-конфиг-*.md 2>/dev/null | tail -10
echo "== 1237: конец =="
