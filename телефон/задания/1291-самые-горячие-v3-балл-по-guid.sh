#!/data/data/com.termux/files/usr/bin/bash
# 1291: САМЫЕ ГОРЯЧИЕ v3 — БАЛЛ ИЗ ТАРГЕТ-СКОРИНГ ПО GUID.
# 1290 показал: в рассмотрении балл у горячих строк пуст — сортировка
# не работала. Настоящие баллы в таргет-скоринг.csv (без заголовка):
# [1]балл [2]регион [3]дата [4]возраст [5]guid; в ранге guid — 1-й столбец.
# Ссылка: рассмотрение [9] по инн [7]. Плюс диагностика папки проводника
# (realpath + ls). В эхо — счётчики и баллы. Без ФИО, ИНН, guid, ссылок.
echo "== 1291: самые горячие v3 =="

W="$HOME/ефрсб-разведка"
M="$HOME/storage/shared/kord-работа"
RANG="$W/горячие-ранг.csv"
RASSM="$W/горячие-рассмотрение.csv"
SCORE="$W/таргет-скоринг.csv"
OUT="$M/самые-горячие.txt"
TMP="$W/tmp-1291.tsv"

[ -f "$RANG" ] || { echo "нет ранга"; exit 1; }
[ -f "$SCORE" ] || { echo "нет скоринга"; exit 1; }

echo "папка проводника: $(realpath "$M" 2>/dev/null || echo путь-не-решён)"
ls -la "$M" 2>/dev/null | awk 'NR>1 {print $NF" ("$5" байт)"}' | head -20

: > "$TMP"
while IFS=';' read -r G FIO INN TYP DT; do
  [ -z "$G" ] && continue
  BAL=$(awk -F';' -v K="$G" '$5==K {print $1; exit}' "$SCORE")
  LNK=""
  if [ -f "$RASSM" ]; then
    LNK=$(awk -F';' -v K="$INN" '$7==K {print $9; exit}' "$RASSM")
  fi
  printf '%s\t%s\t%s\n' "${BAL:-0}" "${LNK:-}" "$G;$FIO;$INN;$TYP;$DT" >> "$TMP"
done < "$RANG"

{
  echo "САМЫЕ ГОРЯЧИЕ — $(date '+%d.%m.%Y %H:%M') — по убыванию балла"
  echo
  sort -t$'\t' -k1,1rn "$TMP" | awk -F'\t' '{n++; print n". "$3" | балл "$1; print "   Ссылка: "($2==""?"не найдена":$2)}'
} > "$OUT"

rm -f "$TMP"
cp "$OUT" "$W/самые-горячие.txt" 2>/dev/null

SZ=$(wc -c < "$OUT")
SHA=$(sha256sum "$OUT" | cut -c1-16)
echo "файл: самые-горячие.txt (v3) перезаписан"
echo "позиций: $(grep -cE '^[0-9]+\. ' "$OUT"); со ссылкой: $(grep -c '   Ссылка: http' "$OUT"); байт: $SZ; sha256:$SHA"
echo "баллы по порядку: $(grep -oE 'балл [0-9]+' "$OUT" | awk '{printf "%s ", $2}')"
echo "== 1291: конец =="
