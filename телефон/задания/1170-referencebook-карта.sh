#!/data/data/com.termux/files/usr/bin/bash
# 1170: КОНВЕЙЕР — контексты referencebook и getLegalCases, карта чанков целиком.
# 1169: common.js — валидаторы, не эндпоинты; в main.js regions нет; в chunk18 есть слово referencebook.
# Только чтение. Артефакты: ~/ефрсб-разведка/.
echo "== 1170: referencebook и карта чанков =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "--- 1. runtime.js целиком (карта чанков) ---"
cat runtime.js
echo

echo "--- 2. контекст referencebook в chunk18 ---"
grep -o '.\{0,150\}referencebook.\{0,150\}' chunk18.js | head -4

echo "--- 3. контекст getLegalCases в chunk18 ---"
grep -o '.\{0,150\}getLegalCases.\{0,150\}' chunk18.js | head -4

echo "--- 4. контекст bankruptcateg в chunk18 ---"
grep -o '.\{0,150\}ankruptcateg.\{0,150\}' chunk18.js | head -4

echo "== 1170: конец =="
