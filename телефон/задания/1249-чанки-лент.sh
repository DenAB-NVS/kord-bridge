#!/data/data/com.termux/files/usr/bin/bash
# 1249: ЧАНКИ ЛЕНТ — КОД СЕРВИСОВ.
# 1248: таблица маршрутов раскрыта: лента ЕФРСБ -> чанк 8841
# (BankruptMessageCardModule), sfactmessages -> 7447, biddings -> 2985.
# Хэши из карты 1246. Скачиваем три чанка и вытаскиваем из них
# backendUrl-присвоения и шаблоны http-вызовов с параметрами.
# Тела локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1249: чанки лент =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
for PAIR in "8841 df9dc9358ede6d5f" "7447 716c610967ffd08d" "2985 a1ccce02652615ad"; do
  set -- $PAIR
  C=$(curl -s -m 60 -A "$UA" -H "Referer: https://fedresurs.ru/" -o "чанк-$1.js" -w "%{http_code}" "https://fedresurs.ru/$1.$2.js")
  echo "чанк $1: HTTP $C, $(wc -c < чанк-$1.js) байт"
  sleep 2
done

echo "-- backendUrl в чанках --"
grep -ohE 'backendUrl="[a-zA-Z0-9/_-]+"' чанк-8841.js чанк-7447.js чанк-2985.js 2>/dev/null | sort | uniq -c | sort -rn | head -20

echo "-- http-вызовы в чанке 8841 (лента ЕФРСБ) --"
grep -oE 'get\(`[^`]{3,90}`' чанк-8841.js 2>/dev/null | sort -u | head -15

echo "-- http-вызовы в чанке 7447 --"
grep -oE 'get\(`[^`]{3,90}`' чанк-7447.js 2>/dev/null | sort -u | head -15

echo "-- http-вызовы в чанке 2985 (biddings) --"
grep -oE 'get\(`[^`]{3,90}`' чанк-2985.js 2>/dev/null | sort -u | head -15
echo "== 1249: конец =="
