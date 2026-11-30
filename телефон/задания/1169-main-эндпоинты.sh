#!/data/data/com.termux/files/usr/bin/bash
# 1169: КОНВЕЙЕР — common.js (1420 байт — заглушка) и выемка эндпоинтов из main.js.
# 1168: в chunk18 эндпоинтов нет; prsnbankrupts/cmpbankrupts были в main.js — значит и остальное там.
# Только чтение. Артефакты: ~/ефрсб-разведка/.
echo "== 1169: main.js — все эндпоинты =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

echo "--- 1. что в common.js (1420 байт) ---"
head -c 800 common.js
echo

echo "--- 2. runtime.js при необходимости ---"
if [ ! -f runtime.js ]; then
  curl -s -m 60 -A "$UA" -o runtime.js "https://bankrot.fedresurs.ru/runtime.js"
fi
echo "runtime.js: $(wc -c < runtime.js) байт"

echo "--- 3. карта чанков из runtime.js ---"
grep -o '[0-9]\{1,2\}:[a-z0-9]\{20\}' runtime.js | head -30

echo "--- 4. все эндпоинт-подобные строки в main.js ---"
grep -o '"[a-zA-Z]*egion[a-zA-Z]*"' main.js | sort -u
grep -o '"[a-zA-Z]*egalCase[a-zA-Z]*"' main.js | sort -u
grep -o '"[a-zA-Z]*essage[a-zA-Z]*"' main.js | sort -u
grep -o '"[a-zA-Z]*ategor[a-zA-Z]*"' main.js | sort -u

echo "--- 5. контекст regions в main.js ---"
grep -o '.\{0,120\}egions.\{0,120\}' main.js | head -6

echo "== 1169: конец =="
