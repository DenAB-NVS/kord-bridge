#!/data/data/com.termux/files/usr/bin/bash
# 1290: САМЫЕ ГОРЯЧИЕ v2 — ПО УБЫВАНИЮ БАЛЛА + ПРЯМЫЕ ССЫЛКИ.
# разведка 1289: у горячие-ранг.csv нет ни заголовка, ни столбца балла
# (guid;фио;инн;тип;дата), а балл и ссылка живут в
# горячие-рассмотрение.csv: [1]тип [2]балл [3]регион [4]дата
# [5]возраст-дней [6]фио [7]инн [8]guid [9]ссылка.
# Сборка: строка ранга (формат как отобрали) + балл из рассмотрения
# по инн, сортировка по баллу по убыванию, прямая ссылка к каждому.
# Файл: ~/storage/shared/kord-работа/самые-горячие.txt + копия в разведке.
# В эхо — только счётчики и баллы. Без ФИО, ИНН, guid, ссылок.
echo "== 1290: самые горячие v2 =="

W="$HOME/ефрсб-разведка"
M="$HOME/storage/shared/kord-работа"
RANG="$W/горячие-ранг.csv"
RASSM="$W/горячие-рассмотрение.csv"
OUT="$M/самые-горячие.txt"
TMP="$W/tmp-1290.tsv"

[ -f "$RANG" ] || { echo "нет ранга"; exit 1; }
[ -f "$RASSM" ] || { echo "нет рассмотрения"; exit 1; }

: > "$TMP"
while IFS=';' read -r G FIO INN TYP DT; do
  [ -z "$INN" ] && continue
  LINE=$(awk -F';' -v K="$INN" '$7==K {print; exit}' "$RASSM")
  if [ -n "$LINE" ]; then
    BAL=$(printf '%s' "$LINE" | awk -F';' '{print $2}')
    LNK=$(printf '%s' "$LINE" | awk -F';' '{print $9}')
  else
    BAL=0
    LNK=""
  fi
  printf '%s\t%s\t%s\n' "${BAL:-0}" "${LNK:-}" "$G;$FIO;$INN;$TYP;$DT" >> "$TMP"
done < "$RANG"

{
  echo "САМЫЕ ГОРЯЧИЕ — $(date '+%d.%m.%Y %H:%M') — по убыванию балла"
  echo "формат: строка ранга | балл + прямая ссылка"
  echo
  sort -t$'\t' -k1,1rn "$TMP" | awk -F'\t' '{n++; print n". "$3" | балл "$1; print "   Ссылка: "($2==""?"не найдена":$2)}'
} > "$OUT"

rm -f "$TMP"
cp "$OUT" "$W/самые-горячие.txt" 2>/dev/null

SZ=$(wc -c < "$OUT")
SHA=$(sha256sum "$OUT" | cut -c1-16)
WITHURL=$(grep -c '   Ссылка: http' "$OUT")
echo "файл: самые-горячие.txt (v2, по баллу) — ~/storage/shared/kord-работа + копия"
echo "позиций: $(grep -c ' | балл ' "$OUT"); со ссылкой: $WITHURL; байт: $SZ; sha256:$SHA"
echo "баллы по порядку: $(grep ' | балл ' "$OUT" | sed 's/.* | балл //' | tr '\n' ' ')"
echo "== 1290: конец =="
