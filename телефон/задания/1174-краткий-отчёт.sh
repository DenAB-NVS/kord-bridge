#!/data/data/com.termux/files/usr/bin/bash
# 1174: КРАТКИЙ ОТЧЁТ по результатам 1172 — локально, вывод строго короткий (эхо ломается на больших файлах).
echo "== 1174: краткий отчёт =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

for F in moskva-1.json moskva-2.json mo-1.json; do
  if [ -f "$F" ]; then
    echo "$F: $(wc -c < "$F") байт, должников: $(grep -co '"fio"' "$F" 2>/dev/null || echo 0)"
  else
    echo "$F: НЕТ"
  fi
done

echo "регионы в limit100:"
grep -o '"region":"[^"]*"' moskva-2.json 2>/dev/null | sort | uniq -c | head -5

echo "первые 150 символов Москвы:"
head -c 150 moskva-1.json 2>/dev/null
echo

echo "первые 150 символов МО:"
head -c 150 mo-1.json 2>/dev/null
echo

echo "== 1174: конец =="
