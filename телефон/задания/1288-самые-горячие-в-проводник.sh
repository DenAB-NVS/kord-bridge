#!/data/data/com.termux/files/usr/bin/bash
# 1288: САМЫЕ ГОРЯЧИЕ — ИТОГОВЫЙ TXT В ПРОВОДНИК + ПРЯМЫЕ ССЫЛКИ.
# хотим список горячих (формат строк горячих-ранг.csv как отобрали ранее)
# и к каждому прямую ссылку из горячие-ссылки.txt (как делали раньше).
# файл кладём в зеркало ~/storage/shared/kord-работа (папка в проводнике)
# и копию в ~/ефрсб-разведка. В эхо — только счётчики, БЕЗ персональных данных.
echo "== 1288: самые горячие в проводник =="

W="$HOME/ефрсб-разведка"
M="$HOME/storage/shared/kord-работа"
mkdir -p "$M" 2>/dev/null

GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
SRC="$W/горячие-ранг.csv"
LNK="$W/горячие-ссылки.txt"
OUT="$M/самые-горячие.txt"

if [ ! -f "$SRC" ]; then echo "нет источника горячие-ранг.csv"; exit 1; fi
if [ ! -f "$LNK" ]; then echo "нет источника горячие-ссылки.txt"; exit 1; fi

# первая строка без guid — значит это заголовок, пропускаем
if head -1 "$SRC" | grep -qE "$GPAT"; then
  ROWS=$(cat "$SRC")
else
  ROWS=$(tail -n +2 "$SRC")
fi

{
  echo "САМЫЕ ГОРЯЧИЕ — $(date '+%d.%m.%Y %H:%M')"
  echo "формат: строка ранга + прямая ссылка"
  echo
  N=0
  printf '%s\n' "$ROWS" | while IFS= read -r ROW; do
    [ -z "$ROW" ] && continue
    N=$((N+1))
    GD=$(printf '%s' "$ROW" | grep -oE "$GPAT" | head -1)
    URL=""
    if [ -n "$GD" ]; then
      URL=$(grep -F "$GD" "$LNK" | head -1 | grep -oE 'https?://[^[:space:];"]+' | head -1)
    fi
    echo "$N. $ROW"
    if [ -n "$URL" ]; then
      echo "   Ссылка: $URL"
    else
      echo "   Ссылка: не найдена"
    fi
  done
} > "$OUT"

cp "$OUT" "$W/самые-горячие.txt" 2>/dev/null

SZ=$(wc -c < "$OUT")
LN=$(wc -l < "$OUT")
SHA=$(sha256sum "$OUT" | cut -c1-16)
WITHURL=$(grep -c '   Ссылка: http' "$OUT")
echo "файл: самые-горячие.txt — ~/storage/shared/kord-работа + копия в ~/ефрсб-разведка"
echo "строк всего: $LN; позиций со ссылкой: $WITHURL; байт: $SZ; sha256:$SHA"
echo "== 1288: конец =="
