#!/data/data/com.termux/files/usr/bin/bash
# 1162: РЕВЕРС-API сайта ЕФРСБ — ищем внутренний JSON-API фронтенда.
# Сайт (Angular) получает данные через JSON API — найдём его адрес в JS-бандле.
# Если найдём и он ответит без JS-стены — прямой канал с фильтрами (регион 77/50, физлица).
# Только чтение. Артефакты: ~/ефрсб-разведка/.
echo "== 1162: реверс-API сайта ЕФРСБ =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

echo "--- 1. оболочка сайта ---"
curl -s -m 60 -A "$UA" -o shell.html "https://bankrot.fedresurs.ru/bankrupts"
echo "shell.html: $(wc -c < shell.html) байт"
grep -o 'src="[^"]*"' shell.html | head -12

echo "--- 2. качаем JS-бандлы ---"
for U in $(grep -o 'src="[^"]*"' shell.html | sed 's/src="//;s/"//' | grep -v '^http.*gravatar' | head -5); do
  case "$U" in
    http*) FU="$U" ;;
    /*) FU="https://bankrot.fedresurs.ru$U" ;;
    *) FU="https://bankrot.fedresurs.ru/$U" ;;
  esac
  FN="js-$(echo "$U" | sed 's|.*/||;s|?.*||')"
  curl -s -m 120 -A "$UA" -o "$FN" "$FU"
  echo "$FN: $(wc -c < $FN) байт <- $FU"
done

echo "--- 3. ищем адреса API в бандлах ---"
cat js-* 2>/dev/null > all.js
echo "всего JS: $(wc -c < all.js) байт"
echo "-- фрагменты с api --"
grep -o '[a-zA-Z0-9:./_-]*api[a-zA-Z0-9:./_-]*' all.js | sort -u | head -40
echo "-- относительные пути --"
grep -o '"/[a-zA-Z0-9][a-zA-Z0-9/_-]*"' all.js | sort -u | head -60

echo "== 1162: конец =="
