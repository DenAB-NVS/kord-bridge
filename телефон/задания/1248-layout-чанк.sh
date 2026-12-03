#!/data/data/com.termux/files/usr/bin/bash
# 1248: LAYOUT-ЧАНК 7519 — НАСТОЯЩАЯ ТАБЛИЦА МАРШРУТОВ.
# 1247: main2 грузит только layout-чанк .e(7519) (LayoutModule); вся
# таблица маршрутов и ссылки на остальные ~60 чанков — внутри него.
# Хэш из карты 1246: 7519 -> 0a031bd8e8fbadc4. Скачиваем layout, локально
# достаём chunk-id для message-секций и backendUrl-присвоения сервисов.
# В эхо — фрагменты кода; тела локально. ~/ефрсб-разведка/
echo "== 1248: layout-чанк =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
C=$(curl -s -m 60 -A "$UA" -H "Referer: https://fedresurs.ru/" -o портал-layout.js -w "%{http_code}" "https://fedresurs.ru/7519.0a031bd8e8fbadc4.js")
echo "layout: HTTP $C, $(wc -c < портал-layout.js) байт"

echo "-- chunk-загрузки в layout --"
grep -oE '\.e\([0-9]{2,4}\)' портал-layout.js | sort | uniq -c | sort -rn | head -30

echo "-- контексты message-секций (с загрузчиками) --"
grep -oE '(bankruptmessages|sfactmessages|biddings|bankruptreports).{200}' портал-layout.js | head -8

echo "-- backendUrl-присвоения в layout --"
grep -oE 'backendUrl="[a-zA-Z0-9/_-]+"' портал-layout.js | sort | uniq -c | sort -rn | head -30
echo "== 1248: конец =="
