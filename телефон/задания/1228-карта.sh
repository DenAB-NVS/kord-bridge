#!/data/data/com.termux/files/usr/bin/bash
# 1228: КАРТА ЭНДПОИНТОВ — разбор main-бандла портала.
# 1227 дал 404 на /backend/sfactmessages*: Referer пропускает, путь неверный.
# Скачиваем index и main-бандл, вытаскиваем все обращения к /backend —
# точные шаблоны путей и как реально вызывается sfactmessages.
# В эхо — только пути (публичный код сайта, без личных данных). ~/ефрсб-разведка/
echo "== 1228: карта эндпоинтов =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
IDX=$(mktemp)
curl -s -m 30 -A "$UA" -H "Accept: text/html" -o "$IDX" -w "index: HTTP %{http_code}, %{size_download} байт\n" https://fedresurs.ru/

JS=$(grep -oE '[a-zA-Z0-9/_.-]*main[a-zA-Z0-9_.-]*\.js' "$IDX" | head -1)
echo "бандл в index: $JS"

if [ -n "$JS" ]; then
  case "$JS" in
    http*) URL="$JS" ;;
    /*) URL="https://fedresurs.ru$JS" ;;
    *) URL="https://fedresurs.ru/$JS" ;;
  esac
  curl -s -m 90 -A "$UA" -o main.js -w "бандл: HTTP %{http_code}, %{size_download} байт\n" "$URL"
  echo "-- все пути /backend из бандла --"
  grep -oE '/backend/[A-Za-z0-9/_.${}-]+' main.js | sort -u | head -30
  echo "-- контекст sfactmessages --"
  grep -oE '[A-Za-z0-9/_${}.?=&-]*sfactmessages[A-Za-z0-9/_${}.?=&-]*' main.js | sort -u | head -10
  echo "-- контекст persons --"
  grep -oE '[A-Za-z0-9/_${}.?=&-]*persons[A-Za-z0-9/_${}.?=&-]*' main.js | sort -u | head -10
else
  echo "ОШИБКА: main-бандл в index не найден"
fi
rm -f "$IDX"
echo "== 1228: конец =="
