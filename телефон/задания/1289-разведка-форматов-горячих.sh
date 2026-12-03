#!/data/data/com.termux/files/usr/bin/bash
# 1289: РАЗВЕДКА ФОРМАТОВ ГОРЯЧИХ СПИСКОВ.
# почему: 1288 собрал список, но отбор вышел по алфавиту, а ссылки
# не сопоставились ("не найдена"). Прежде чем пересобирать — узнаём
# заголовки, типы полей и ключи сопоставления. В эхо — только заголовки,
# типы полей, счётчики и числовые баллы. Без ФИО, ИНН, guid.
echo "== 1289: разведка форматов =="

W="$HOME/ефрсб-разведка"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
L="$W/горячие-ссылки.txt"

ftypes() {
  F="$1"
  echo "--- $(basename "$F") ---"
  [ -f "$F" ] || { echo "файла нет"; return; }
  echo "строк данных: $(tail -n +2 "$F" | grep -c .)"
  head -1 "$F" | awk -F';' '{printf "заголовки:"; for(i=1;i<=NF;i++) printf " [%d]%s", i, $i; print ""}'
  ROW=$(tail -n +2 "$F" | grep -m1 .)
  printf '%s\n' "$ROW" | awk -F';' '{printf "типы:"; for(i=1;i<=NF;i++){v=$i; t="текст"; if(v ~ /^[0-9]{10,12}$/) t="инн"; else if(v ~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/) t="дата"; else if(v ~ /^[0-9]+([.,][0-9]+)?$/) t="число"; else if(v ~ /[0-9a-f]{8}-[0-9a-f]{4}/) t="guid"; printf " [%d]%s", i, t} print ""}'
  NF=$(printf '%s\n' "$ROW" | awk -F';' '{print NF}')
  for i in $(seq 1 $NF); do
    ISNUM=$(tail -n +2 "$F" | awk -F';' -v c=$i '$c !~ /^[0-9]+([.,][0-9]+)?$/ {bad=1} END{print (bad?"нет":"да")}')
    if [ "$ISNUM" = "да" ]; then
      echo "  столбец $i значения: $(tail -n +2 "$F" | awk -F';' -v c=$i '{printf "%s ", $c}'; echo)"
    fi
  done
}

ftypes "$W/горячие-ранг.csv"
ftypes "$W/горячие.csv"
ftypes "$W/горячие-рассмотрение.csv"

echo "--- таргет-скоринг.csv ---"
SC="$W/таргет-скоринг.csv"
[ -f "$SC" ] && head -1 "$SC"
[ -f "$SC" ] && echo "строк: $(tail -n +2 "$SC" | grep -c .); первые 5 значений 1-го столбца: $(tail -n +2 "$SC" | head -5 | cut -d';' -f1 | tr '\n' ' ')"

echo "--- горячие-ссылки.txt ---"
[ -f "$L" ] || { echo "файла нет"; exit 1; }
echo "строк: $(grep -c . "$L"); с guid: $(grep -cE "$GPAT" "$L"); с инн: $(grep -cE '[0-9]{10,12}' "$L"); с URL: $(grep -cE 'https?://' "$L"); с ; : $(grep -c ';' "$L")"

SRC="$W/горячие-ранг.csv"
if [ -f "$SRC" ]; then
  GDS=$(grep -oE "$GPAT" "$SRC" | sort -u)
  TG=$(printf '%s\n' "$GDS" | grep -c .)
  CG=0; for g in $GDS; do grep -qF "$g" "$L" && CG=$((CG+1)); done
  echo "guid из ранга, найденных в ссылках: $CG из $TG"
  INNS=$(tail -n +2 "$SRC" | grep -oE '[0-9]{10,12}' | sort -u)
  TI=$(printf '%s\n' "$INNS" | grep -c .)
  CI=0; for x in $INNS; do grep -qF "$x" "$L" && CI=$((CI+1)); done
  echo "инн из ранга, найденных в ссылках: $CI из $TI"
fi
echo "== 1289: конец =="
