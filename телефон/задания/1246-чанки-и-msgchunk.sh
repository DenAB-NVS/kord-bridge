#!/data/data/com.termux/files/usr/bin/bash
# 1246: ЛЕНИВЫЕ ЧАНКИ + НОЯБРЬСКИЕ MSGCHUNK.
# 1245: в main2 только 2 сервиса — остальные в ленивых чанках; карта их
# имён сидит в runtime.js (4,8 КБ, на диске). Также с ноября на диске
# лежат msgchunk-файлы (чанки страницы /messages банкротного сайта) —
# там код поиска сообщений ЕФРСБ. Всё локально; в эхо — маршруты/имена.
echo "== 1246: чанки =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- карта чанков в runtime портала (разбивка по ;) --"
sed 's/;/;\n/g' портал-runtime.js | grep -E 'chunk|\.js' | head -20

echo "-- числа:хэши в runtime --"
grep -oE '[0-9]{1,5}:"[a-zA-Z0-9._-]{6,40}"' портал-runtime.js | head -40

echo "-- ноябрьские msgchunk на диске --"
ls -la msgchunk-* 2>/dev/null

echo "-- message-маршруты в msgchunk --"
grep -ohE '"[a-zA-Z0-9/_-]*messages[a-zA-Z0-9/_-]*"' msgchunk-*.js 2>/dev/null | sort | uniq -c | sort -rn | head -20

echo "-- backend-маршруты в msgchunk --"
grep -ohE 'backend/[a-zA-Z0-9/_?=-]+' msgchunk-*.js 2>/dev/null | sort | uniq -c | sort -rn | head -20
echo "== 1246: конец =="
