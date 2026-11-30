#!/data/data/com.termux/files/usr/bin/bash
# 1175: ДИАГНОСТИКА И РЕМОНТ эхо-канала — task-эхо с 01:49 пишутся симлинками (пульсы норм).
echo "== 1175: ремонт эхо =="

D=$(find "$HOME" -maxdepth 5 -type d -name "kord-echo" 2>/dev/null | head -1)
echo "клон эхо: $D"
if [ -n "$D" ]; then
  ls -la "$D/эхо" 2>/dev/null | tail -8
  cd "$D" || exit 1
  for f in эхо/2026-12-01_01-4*.md эхо/2026-12-01_01-5*.md; do
    if [ -L "$f" ] && [ -e "$f" ]; then
      cp -L "$f" "$f.real" && mv -f "$f.real" "$f" && echo "ремонт: $f"
    elif [ -L "$f" ]; then
      echo "битая ссылка: $f -> $(readlink "$f")"
    fi
  done
  git status --short | head -5
fi
echo "== 1175: конец =="
