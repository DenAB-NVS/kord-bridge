#!/data/data/com.termux/files/usr/bin/bash
# 1274: ТАНЕЦ С QRATOR — КУКА ИЗ 451, ЗАТЕМ ЛЕНТА.
# 1273: 451 ставит QRATOR и отдаёт куку qrator_ssid2 прямо
# в отказе; /bankruptcy без параметров уже дал 200, а
# /publications без параметров дал 400 (сам бэкенд требует
# параметры — лента доступна!). Рецепт: прогрев с -c jar,
# затем основной запрос с -b jar.
# В эхо — коды/размеры/имена полей; кука и guid скрыты.
# ~/ефрсб-разведка/
echo "== 1274: танец с QRATOR =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
P_HOST="https://fedresurs.ru"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

G=$(grep -ohE "$GPAT" таргет-досье.txt таргет-профили.csv 2>/dev/null | sort | uniq -c | sort -rn | awk '{print $2}' | head -1)

echo "-- что требует бэкенд (тело 400, имена/сообщение) --"
sed -E 's/[0-9a-f]{8}-[0-9a-f-]{27}/<GUID>/g' диаг-проба.json 2>/dev/null | head -5

if [ -n "$G" ]; then
  rm -f qrator-jar.txt
  for TRY in 1 2 3; do
    echo "-- попытка $TRY: прогрев (ловим куку QRATOR) --"
    CW=$(curl -s -m 45 -A "$UA" --compressed -c qrator-jar.txt \
      -H "Accept: application/json, text/plain, */*" \
      -H "Referer: $P_HOST/entity/person" \
      -o /dev/null -w "%{http_code}" \
      "$P_HOST/backend/persons/$G/main")
    echo "прогрев main: HTTP $CW, кука: $(grep -c qrator qrator-jar.txt 2>/dev/null)"
    sleep 2

    C=$(curl -s -m 60 -A "$UA" --compressed -b qrator-jar.txt -c qrator-jar.txt \
      -H "Accept: application/json, text/plain, */*" \
      -H "Accept-Language: ru-RU,ru;q=0.9" \
      -H "Referer: $P_HOST/entity/person/$G" \
      -o лента-проба.json -w "%{http_code}" \
      "$P_HOST/backend/persons/$G/publications?offset=0&limit=10")
    echo "publications: HTTP $C, $(wc -c < лента-проба.json) байт"
    if [ "$C" = "200" ] && head -c 1 лента-проба.json | grep -q '{'; then
      echo "-- имена полей ответа ленты (без значений) --"
      grep -ohE '"[a-zA-Z]+":' лента-проба.json | sort -u | head -25
      break
    fi
    sleep 2
  done
else
  echo "guid-кандидат не найден"
fi
echo "== 1274: конец =="
