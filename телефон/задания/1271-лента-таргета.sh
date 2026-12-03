#!/data/data/com.termux/files/usr/bin/bash
# 1271: GUID ТАРГЕТА ИЗ ДОСЬЕ -> ЖИВАЯ ЛЕНТА ПУБЛИКАЦИЙ.
# 1270: на диске таргет-досье.txt, таргет-профили.csv и др.;
# 2069 guid-строк. Берём guid из таргет-файлов, проверяем
# через /backend/persons/<guid>/main, при 200 дёргаем ленту
# /publications?offset=0&limit=10.
# GUID не печатаем; ответ ленты — локально; в эхо только код,
# размер и имена полей.
# ~/ефрсб-разведка/
echo "== 1271: guid таргета -> лента публикаций =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
P_HOST="https://fedresurs.ru"
MASK='s/[0-9a-f]{8}-[0-9a-f-]{27}/<GUID>/g'
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

echo "-- контексты guid в таргет-файлах (замаскировано) --"
grep -ohE '"[a-zA-Z]*[Gg]uid[a-zA-Z]*"[^,}"]{0,45}' таргет-досье.txt таргет-*.csv 2>/dev/null | sed -E "$MASK" | sort -u | head -10

echo "-- guid-кандидаты из таргет-досье (по частоте, значения скрыты) --"
CANDS=$(grep -ohE "$GPAT" таргет-досье.txt таргет-профили.csv 2>/dev/null | sort | uniq -c | sort -rn | awk '{print $2}' | head -3)
echo "кандидатов: $(echo "$CANDS" | grep -c . )"

OK=0
for G in $CANDS; do
  C=$(curl -sL -m 45 -A "$UA" -H "Accept: application/json" \
    -H "Referer: $P_HOST/entity/person" -o проба-main.json \
    -w "%{http_code}" "$P_HOST/backend/persons/$G/main")
  echo "main: HTTP $C, $(wc -c < проба-main.json) байт"
  sleep 1
  if [ "$C" = "200" ] && head -c 1 проба-main.json | grep -q '{'; then
    OK=1
    C2=$(curl -sL -m 60 -A "$UA" -H "Accept: application/json" \
      -H "Referer: $P_HOST/entity/person" -o лента-проба.json \
      -w "%{http_code}" "$P_HOST/backend/persons/$G/publications?offset=0&limit=10")
    echo "publications: HTTP $C2, $(wc -c < лента-проба.json) байт"
    if [ "$C2" = "200" ] && head -c 1 лента-проба.json | grep -q '{'; then
      echo "-- имена полей ответа ленты (без значений) --"
      grep -ohE '"[a-zA-Z]+":' лента-проба.json | sort -u | head -25
    fi
    break
  fi
done
[ "$OK" = "0" ] && echo "карточка по кандидатам не ответила"
echo "== 1271: конец =="
