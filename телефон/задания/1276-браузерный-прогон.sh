#!/data/data/com.termux/files/usr/bin/bash
# 1276: ПРОГОН ЧЕРЕЗ НАСТОЯЩИЙ БРАУЗЕР — QRATOR JS-ЧЕЛЛЕНДЖ.
# 1275: keep-alive и sec-fetch не помогли — QRATOR, видимо,
# меряет TLS-отпечаток (JA3) curl'а. Козырь: настоящий Chrome
# на этом же телефоне и IP. Открываем карточку в браузере через
# am start, ждём валидации QRATOR, затем повторяем запрос ленты
# curl'ом с тем же IP.
# В эхо — только коды/размеры/имена полей; URL с guid НЕ
# печатаем (урок 1275: %{url_effective} утечка guid).
# ~/ефрсб-разведка/
echo "== 1276: браузерный прогон QRATOR =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36"
P_HOST="https://fedresurs.ru"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

G=$(grep -ohE "$GPAT" таргет-досье.txt таргет-профили.csv 2>/dev/null | sort | uniq -c | sort -rn | awk '{print $2}' | head -1)

if [ -z "$G" ]; then
  echo "guid-кандидат не найден"
else
  echo "-- открываю карточку в браузере (QRATOR JS-челлендж) --"
  am start -a android.intent.action.VIEW -d "$P_HOST/entity/person/$G" >/dev/null 2>&1 \
    || termux-open-url "$P_HOST/entity/person/$G" >/dev/null 2>&1 \
    && echo "браузер запущен"

  echo "-- жду 25 сек (валидация QRATOR в браузере) --"
  sleep 25

  echo "-- повтор ленты curl'ом с того же IP --"
  rm -f qrator-jar.txt
  curl -s -m 90 --http2 --compressed -A "$UA" \
    -b qrator-jar.txt -c qrator-jar.txt \
    -H "Accept: application/json, text/plain, */*" \
    -H "Accept-Language: ru-RU,ru;q=0.9" \
    -H "Origin: $P_HOST" \
    -H "Referer: $P_HOST/entity/person/$G" \
    -H 'sec-ch-ua: "Not_A Brand";v="8", "Chromium";v="120", "Google Chrome";v="120"' \
    -H "sec-ch-ua-mobile: ?1" \
    -H "sec-fetch-dest: empty" \
    -H "sec-fetch-mode: cors" \
    -H "sec-fetch-site: same-origin" \
    -o /dev/null -o лента-браузер.json \
    -w "код: %{http_code}\n" \
    "$P_HOST/backend/persons/$G/main" \
    "$P_HOST/backend/persons/$G/publications?offset=0&limit=10"
  echo "лента: $(wc -c < лента-браузер.json) байт"
  if head -c 1 лента-браузер.json 2>/dev/null | grep -q '{'; then
    echo "-- имена полей ответа ленты (без значений) --"
    grep -ohE '"[a-zA-Z]+":' лента-браузер.json | sort -u | head -25
  fi
fi
echo "== 1276: конец =="
