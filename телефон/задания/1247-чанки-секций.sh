#!/data/data/com.termux/files/usr/bin/bash
# 1247: КАКИЕ ЧАНКИ ГРУЗЯТ MESSAGE-СЕКЦИИ.
# 1246: карта чанков runtime извлечена (~66 штук, id.хэш.js); ноябрьские
# msgchunk — только jquery/bootstrap, тупик. Теперь: найти в main2, какие
# чанки подгружают секции bankruptmessages/sfactmessages/biddings
# (loadChildren с .e(id)), чтобы затем скачать их и вскрыть код сервисов.
# Всё локально; в эхо — фрагменты кода (без личных данных).
echo "== 1247: чанки секций =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- все chunk-загрузки в main2 --"
grep -oE '\.e\([0-9]{2,4}\)' портал-main2.js | sort | uniq -c | sort -rn | head -25

echo "-- loadChildren-контексты --"
grep -oE '.{60}loadChildren.{140}' портал-main2.js | head -12

echo "-- route-конфиги message-секций --"
grep -oE 'path:"(bankruptmessages|sfactmessages|biddings|bankruptreports)".{220}' портал-main2.js | head -8
echo "== 1247: конец =="
