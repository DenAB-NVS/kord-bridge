#!/data/data/com.termux/files/usr/bin/bash
# 1178: ВОССТАНОВЛЕНИЕ битых эхо (01-49-05, 01-52-54, 01-55-59, 02-07-12) в репозиторий kord-echo.
# Числовые СНИЛС/ИНН в кусках JSON маскируются, остальное — без изменений.
echo "== 1178: восстановление эхо =="
D="$HOME/kord-echo"
cd "$D" || exit 1

git pull --rebase origin main -q 2>/dev/null && echo "синхронизировано" || echo "pull: пропущен"

for f in 2026-12-01_01-49-05 2026-12-01_01-52-54 2026-12-01_01-55-59 2026-12-01_02-07-12; do
  src="эхо/$f.md"
  if [ -f "$src" ]; then
    sed -e 's/"snils":"[0-9]*"/"snils":"маска"/g' -e 's/"inn":"[0-9]*"/"inn":"маска"/g' "$src" > "$src.tmp" && mv "$src.tmp" "$src"
    git add "$src"
    echo "восстановлено: $f"
  else
    echo "нет файла: $f"
  fi
done

git commit -m "восстановление эхо 1172-1176" -q && echo "коммит создан" || echo "коммитить нечего"
git push origin main -q && echo "отправлено" || { echo "push не прошёл"; git log --oneline -3; }
git log --oneline -4
echo "== 1178: конец =="
