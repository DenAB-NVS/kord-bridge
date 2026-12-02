#!/data/data/com.termux/files/usr/bin/bash
# Задание 1203: итоги 1199–1201 — из телефона в kord-vykup
set -u
Д=$(date +%Y-%m-%d_%H-%M-%S)
ИТОГ=~/kord-vykup/итоги
СПИСОК=/tmp/kord-1203-список.txt
mkdir -p "$ИТОГ"
find ~/kord-работа ~/kord-echo -maxdepth 4 -type f \( -name "*1199*" -o -name "*1200*" -o -name "*1201*" \) ! -path "*/.git/*" 2>/dev/null | sort -u > "$СПИСОК"
ЧИСЛО=$(wc -l < "$СПИСОК")
НАСЧИТАНО=0
while IFS= read -r Ф; do
  [ -f "$Ф" ] && cp "$Ф" "$ИТОГ/" && НАСЧИТАНО=$((НАСЧИТАНО+1))
done < "$СПИСОК"
cd ~/kord-vykup || { echo "нет клона kord-vykup"; exit 1; }
git add -A >/dev/null 2>&1
git commit -m "итоги 1199-1201 из телефона ($Д)" >/dev/null 2>&1
ПУШ=0
git push "https://x-access-token:$(cat ~/kord-token-denab)@github.com/DenAB-NVS/kord-vykup.git" main >/dev/null 2>&1 && ПУШ=1
ХВОСТ=$(git log --oneline -1 2>/dev/null)
{
  echo "# Задание 1203 — итоги 1199–1201 в kord-vykup"
  echo ""
  echo "- найдено строк в списке: $ЧИСЛО"
  echo "- скопировано файлов: $НАСЧИТАНО"
  echo "- пуш в kord-vykup: $ПУШ (1 = успешно)"
  echo "- последний коммит vykup: $ХВОСТ"
  echo ""
  echo "## Скопированные файлы"
  sed 's|.*/||' "$СПИСОК" | head -30
} > ~/kord-echo/эхо/${Д}-задание-1203.md
