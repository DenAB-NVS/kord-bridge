#!/data/data/com.termux/files/usr/bin/bash
# 1200: СКОРИНГ ВЫРОСШЕЙ БАЗЫ — 52 таргета + ЗРЕЛОСТЬ (возраст процедуры в днях).
# Логика: реструктуризация длится до 3 лет; чем дольше в процедуре, тем ближе срыв плана и горячее кандидат.
# Всё локально, ноль запросов. В эхо — баллы и возрасты, без ФИО. ~/ефрсб-разведка/.
echo "== 1200: скоринг 52 + зрелость =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
NOW=$(date +%s)

region() {
  if grep -q "$1" сб-москва-full.json 2>/dev/null; then echo "Москва"
  elif grep -q "$1" сб-мо-full.json 2>/dev/null; then echo "МО"
  else echo "?"
  fi
}

: > таргет-скоринг.csv
ZREL=0; SRED=0; NOV=0
while IFS=';' read -r G F I K D; do
  D10=${D:0:10}
  R=$(region "$G")
  AGE=$(( (NOW - $(date -d "$D10" +%s)) / 86400 ))
  S=0
  [ -n "$I" ] && S=$((S+10))
  case "$R" in Москва) S=$((S+20));; МО) S=$((S+10));; esac
  if [ "$AGE" -ge 540 ]; then S=$((S+30)); ZREL=$((ZREL+1))
  elif [ "$AGE" -ge 270 ]; then S=$((S+20)); SRED=$((SRED+1))
  else S=$((S+10)); NOV=$((NOV+1))
  fi
  echo "$S;$R;$D10;$AGE;$G" >> таргет-скоринг.csv
done < реструктуризации.csv
sort -t';' -k1,1rn -o таргет-скоринг.csv таргет-скоринг.csv

echo "таргетов: $(wc -l < таргет-скоринг.csv)"
echo "зреющих (1.5+ года): $ZREL; средних (9-18 мес): $SRED; новых (до 9 мес): $NOV"
echo "топ-10 (балл;регион;возраст-дней):"
head -10 таргет-скоринг.csv | awk -F';' '{print $1";"$2";"$4}'

SH="$HOME/storage/shared/kord-работа"
cp -u таргет-скоринг.csv "$SH/таргет-скоринг.csv"
echo "== 1200: конец =="
