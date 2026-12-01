#!/data/data/com.termux/files/usr/bin/bash
# 1184: СВЕЖИЕ РАННИЕ СИГНАЛЫ ЕФРСБ (публикации за 14 дней, Москва+МО) на восстановленной основе.
# Полные данные -> ~/kord-echo/локально/ефрсб-свежие-<ts>.md, в git -> заглушка.
# В stdout ТОЛЬКО статусы и размеры — данные в эхо на GitHub не попадают.
echo "== 1184: свежие сигналы ЕФРСБ =="
W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

TS=$(date +%F_%H-%M-%S)
OUT="$HOME/kord-echo/локально/ефрсб-свежие-$TS.md"
D2=$(date +%F)
D1=$(date -d "14 days ago" +%F 2>/dev/null || date -v-14d +%F)
[ -z "$D1" ] && D1="2026-11-17"
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/messages -H X-Requested-With:XMLHttpRequest"
MOID=$(grep -o '{"id":[0-9]*,"name":"Московская область"}' regions.json | grep -o '[0-9]*' | head -1)
echo "период: $D1..$D2; Москва=45; МО=$MOID"

{
  echo "# ЕФРСБ — свежие ранние сигналы ($TS)"
  echo "Период публикации: $D1 .. $D2. Регионы: Москва (regionId=45)${MOID:+, Московская область ($MOID)}"
  echo
  echo "## 1. Сообщения — Москва (sfactmessages, период 14 дней, limit 50)"
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o msg-moskva.json -w '%{http_code}' "$B/sfactmessages?limit=50&offset=0&dateFrom=$D1&dateTo=$D2&regions=45")
  echo "HTTP $C, размер: $(wc -c < msg-moskva.json) байт"
  echo '```json'
  head -c 4000 msg-moskva.json
  echo; echo '```'
} > "$OUT"

if [ -n "$MOID" ]; then
  sleep 3
  {
    echo
    echo "## 2. Сообщения — Московская область"
    C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o msg-mo.json -w '%{http_code}' "$B/sfactmessages?limit=50&offset=0&dateFrom=$D1&dateTo=$D2&regions=$MOID")
    echo "HTTP $C, размер: $(wc -c < msg-mo.json) байт"
    echo '```json'
    head -c 4000 msg-mo.json
    echo; echo '```'
  } >> "$OUT"
fi

{
  echo
  echo "## 3. Ранние сигналы — фильтр по тексту сообщений"
  echo "(внесудебное банкротство / реструктуризация долгов гражданина — только свежие публикации)"
  cat msg-moskva.json msg-mo.json 2>/dev/null | grep -oE '.{0,120}(внесудебного банкротства|реструктуризации долгов).{0,120}' | head -40
} >> "$OUT"

echo "данные сохранены: $(wc -c < "$OUT") байт"

G="$HOME/kord-echo/эхо/ефрсб-свежие-$TS.md"
printf '# ЕФРСБ — свежие сигналы %s\nОПОВЕЩЕНИЕ: полное содержимое сохранено ТОЛЬКО ЛОКАЛЬНО — локально/ефрсб-свежие-%s.md (в git не уходит).\n' "$TS" "$TS" > "$G"
cd "$HOME/kord-echo" && git add "эхо/ефрсб-свежие-$TS.md" && git commit -m "ефрсб-свежие $TS: только оповещение" -q && git push origin main -q && echo "заглушка отправлена"

echo "== 1184: конец =="
