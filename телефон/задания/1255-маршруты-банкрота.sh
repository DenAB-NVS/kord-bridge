#!/data/data/com.termux/files/usr/bin/bash
# 1255: РАЗБОР БАНКРОТ-MAIN.JS — ГДЕ МАРШРУТЫ.
# 1254: main 682 КБ скачан, но строк /backend/ в нём нет — ЕФРСБ
# ходит к API иначе: либо префикс из baseUrl/интерцептора, либо
# маршруты без него. Ищем известные имена, конфиг URL и все GET.
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1255: маршруты банкрот-main =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- известные имена маршрутов в main --"
grep -oE '"(prsnbankrupts|sfactmessages|bankruptmessages|bankrupts|messages)[^"]*"' банкрот-main.js | sort -u | head -20

echo "-- контексты apiUrl/baseUrl/API_URL --"
grep -oE '.{40}(apiUrl|baseUrl|API_URL).{80}' банкрот-main.js | head -8

echo "-- GET-вызовы с backtick-шаблонами --"
grep -oE 'get\(`[^`]{3,120}`' банкрот-main.js | sort -u | head -30

echo "-- GET-вызовы в кавычках --"
grep -oE 'get\("[^"]{3,120}"' банкрот-main.js | sort -u | head -30
echo "== 1255: конец =="
