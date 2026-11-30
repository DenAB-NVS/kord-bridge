#!/data/data/com.termux/files/usr/bin/bash
# 1173: ВОССТАНОВЛЕНИЕ — чтение результатов 1172 из локальных файлов (эхо 01-49-05 записалось битым).
# Полностью локально, без сетевых запросов. Артефакты: ~/ефрсб-разведка/.
echo "== 1173: восстановление результатов 1172 =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "--- 1. размеры сохранённых файлов ---"
for F in regions.json moskva-1.json moskva-2.json mo-1.json; do
  if [ -f "$F" ]; then
    echo "$F: $(wc -c < "$F") байт"
  else
    echo "$F: НЕТ"
  fi
done

echo "--- 2. Москва, первые записи (limit=15) ---"
head -c 1500 moskva-1.json 2>/dev/null
echo

echo "--- 3. большая страница (limit=100), распределение регионов ---"
grep -o '"region":"[^"]*"' moskva-2.json 2>/dev/null | sort | uniq -c | head -8

echo "--- 4. МО, первые записи ---"
head -c 800 mo-1.json 2>/dev/null
echo

echo "== 1173: конец =="
