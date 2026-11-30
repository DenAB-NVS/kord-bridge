#!/data/data/com.termux/files/usr/bin/bash
# 1164: реверс-API ЕФРСБ — карта чанков (runtime.js) и контексты API-путей в main.js.
# Найдены: prsnbankrupts, cmpbankrupts, sfactmessages, news?limit=15... — нужен контекст и чанк 18 (BankruptsModule).
# Только чтение. Артефакты: ~/ефрсб-разведка/.
echo "== 1164: карта чанков и контексты API =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "--- 1. runtime.js целиком (webpack-карта чанков) ---"
cat js-runtime.089b5fedfbe78dbd6c6a.js
echo

echo "--- 2. контекст prsnbankrupts в main.js ---"
grep -o '.\{0,120\}prsnbankrupts.\{0,120\}' main.js | head -5
echo

echo "--- 3. контекст sfactmessages в main.js ---"
grep -o '.\{0,120\}sfactmessages.\{0,120\}' main.js | head -5
echo

echo "--- 4. контекст ApiUrl в main.js ---"
grep -o '.\{0,140\}ApiUrl.\{0,140\}' main.js | head -6
echo

echo "--- 5. контекст newsSelectedType в main.js ---"
grep -o '.\{0,140\}newsSelectedType.\{0,80\}' main.js | head -3
echo

echo "== 1164: конец =="
