#!/data/data/com.termux/files/usr/bin/bash
# 1168: КОНВЕЙЕР — общий чанк common и полная выемка имён эндпоинтов.
# 1167: справочник регионов идёт через резолвер маршрута (данные в общем чанке common.e7287348cb32630982b5.js).
# Только чтение. Артефакты: ~/ефрсб-разведка/.
echo "== 1168: общий чанк и эндпоинты =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

echo "--- 1. общий чанк common ---"
curl -s -m 120 -A "$UA" -o common.js "https://bankrot.fedres387c98b7dcb32630982b5.js" 2>/dev/null || true
curl -s -m 120 -A "$UA" -o common.js "https://bankrot.fedresurs.ru/common.e7287348cb32630982b5.js"
echo "common.js: $(wc -c < common.js) байт"

echo "--- 2. строки-кандидаты эндпоинтов в common.js ---"
grep -o '"[a-z][a-zA-Z]\{5,\}"' common.js | sort -u | head -60

echo "--- 3. контексты region в common.js ---"
grep -o '.\{0,100\}[Rr]egion.\{0,100\}' common.js | head -8

echo "--- 4. строки-кандидаты эндпоинтов в chunk18.js ---"
grep -o '"[a-z][a-zA-Z]\{5,\}"' chunk18.js | sort -u | head -60

echo "== 1168: конец =="
