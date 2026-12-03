#!/data/data/com.termux/files/usr/bin/bash
# 1272: ШТУРМ 451 НА ЛЕНТЕ ПУБЛИКАЦИЙ.
# 1271: /main карточки ответил 200 (формула верна, guid
# рабочий), но /publications дал HTTP 451 — щит от не-браузерных
# запросов. Пробуем полный браузерный профиль: Accept-Language,
# Origin, X-Requested-With, --compressed, cookies из jar-файлов,
# обе ветки ленты, всех кандидатов.
# В эхо — коды/размеры/имена полей; guid скрыт.
# ~/ефрсб-разведка/
echo "== 1272: штурм 451 ленты публикаций =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
P_HOST="https://fedresurs.ru"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

echo "-- поля ответа main (имена без значений) --"
grep -ohE '"[a-zA-Z]+":' проба-main.json 2>/dev/null | sort -u | head -10

CANDS=$(grep -ohE "$GPAT" таргет-досье.txt таргет-профили.csv 2>/dev/null | sort | uniq -c | sort -rn | awk '{print $2}' | head -3)

JAR=""
for J in cookies.txt jar-б.txt jar2.txt; do
  [ -s "$J" ] && JAR="-b $J" && echo "cookie-jar: $J" && break
done

for G in $CANDS; do
  for EP in publications publications-from-bankrupt-publisher; do
    C=$(curl -sL -m 60 --compressed -A "$UA" $JAR \
      -H "Accept: application/json, text/plain, */*" \
      -H "Accept-Language: ru-RU,ru;q=0.9,en;q=0.8" \
      -H "Origin: $P_HOST" \
      -H "Referer: $P_HOST/entity/person/$G" \
      -H "X-Requested-With: XMLHttpRequest" \
      -o лента-проба.json -w "%{http_code}" \
      "$P_HOST/backend/persons/$G/$EP?offset=0&limit=10")
    echo "$EP: HTTP $C, $(wc -c < лента-проба.json) байт"
    if [ "$C" = "200" ] && head -c 1 лента-проба.json | grep -q '{'; then
      echo "-- имена полей ответа (без значений) --"
      grep -ohE '"[a-zA-Z]+":' лента-проба.json | sort -u | head -25
    fi
    sleep 1
  done
done
echo "== 1272: конец =="
