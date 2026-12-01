#!/data/data/com.termux/files/usr/bin/bash
# 1199: ПОЛНЫЙ РАЗГОН — 10 страниц на регион (весь cap ~2000), обновление всех листов,
# ежедневный автомат (фоновый цикл раз в сутки + boot). Счёт на дни — база должна расти сама.
# Только чтение, пауза 3 сек, личные данные в эхо не попадают. ~/ефрсб-разведка/.
echo "== 1199: полный разгон =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"
MOID=$(grep -o '{"id":[0-9]*,"name":"Московская область"}' regions.json 2>/dev/null | grep -o '[0-9]*' | head -1)
D1=$(date -d "14 days ago" +%F 2>/dev/null || date -v-14d +%F)

collect() {
  RID=$1; RN=$2
  : > сб-$RN-full.json
  for PG in 0 1 2 3 4 5 6 7 8 9; do
    OFF=$((PG*100))
    C=$(curl -s -m 90 -b cookies.txt -A "$UA" $HH $RF -o pg.json -w '%{http_code}' "$B/prsnbankrupts?limit=100&offset=$OFF&regionId=$RID")
    echo "$RN стр.$PG -> HTTP $C, $(wc -c < pg.json) байт"
    [ "$C" != "200" ] && break
    grep -c '"guid"' pg.json | grep -q '^0$' && break
    cat pg.json >> сб-$RN-full.json
    sleep 3
  done
}
collect 45 москва
[ -n "$MOID" ] && collect "$MOID" мо

: > сб-raw.csv
cat сб-москва-full.json сб-мо-full.json 2>/dev/null | tr '{' '\n' | grep '"guid"' | while IFS= read -r L; do
  G=$(printf '%s' "$L" | sed -n 's/.*"guid":"\([^"]*\)".*/\1/p' | head -1)
  F=$(printf '%s' "$L" | sed -n 's/.*"fio":"\([^"]*\)".*/\1/p' | head -1)
  I=$(printf '%s' "$L" | sed -n 's/.*"inn":"\([^"]*\)".*/\1/p' | head -1)
  K=$(printf '%s' "$L" | sed -n 's/.*"code":"\([^"]*\)".*/\1/p' | head -1)
  D=$(printf '%s' "$L" | sed -n 's/.*"date":"\([^"]*\)".*/\1/p' | head -1)
  [ -n "$G" ] && echo "$G;$F;$I;$K;$D"
done >> сб-raw.csv
sort -u сб-raw.csv -o сб-raw.csv
[ -s seen.txt ] || echo "плейсхолдер" > seen.txt
awk -F';' 'FILENAME==ARGV[1]{seen[$1];next} !($1 in seen)' seen.txt сб-raw.csv | grep -v '^плейсхолдер' > сб-new.csv
NEW=$(wc -l < сб-new.csv)
cat сб-new.csv >> база-должников.csv
cut -d';' -f1 сб-new.csv >> seen.txt
sort -u seen.txt -o seen.txt

awk -F';' -v d1="$D1" 'substr($5,1,10)>=d1' база-должников.csv > кандидаты-свежие.csv
awk -F';' '$4=="CitizenAssetsDisposal"' кандидаты-свежие.csv > горячие.csv
awk -F';' '$4=="CitizenDebtRestructuring"' база-должников.csv > реструктуризации.csv
sort -t';' -k5,5r горячие.csv -o горячие-ранг.csv
while IFS=';' read -r G F I K D; do
  [ -n "$I" ] && echo "https://bankrot.fedresurs.ru/bankrupts?searchString=$I"
done < горячие.csv > горячие-ссылки.txt

echo "база всего: $(wc -l < база-должников.csv); новых за прогон: $NEW"
echo "свежих за 14 дней: $(wc -l < кандидаты-свежие.csv); горячих торгов: $(wc -l < горячие.csv)"
echo "таргет (реструктуризации): $(wc -l < реструктуризации.csv); из них свежих: $(awk -F';' -v d1="$D1" 'substr($5,1,10)>=d1' реструктуризации.csv | wc -l)"

SH="$HOME/storage/shared/kord-работа"
mkdir -p "$SH"
for f in база-должников.csv кандидаты-свежие.csv горячие.csv горячие-ранг.csv горячие-ссылки.txt реструктуризации.csv; do
  [ -s "$f" ] && cp -u "$f" "$SH/$f"
done

if [ -z "$KORD_AUTO" ]; then
  cp "$0" "$W/сборщик-ежедневный.sh" 2>/dev/null
  pkill -f 'сборщик-ежедневный' 2>/dev/null
  sleep 1
  nohup bash -c 'W="$HOME/ефрсб-разведка"; while true; do KORD_AUTO=1 bash "$W/сборщик-ежедневный.sh" >/dev/null 2>&1; sleep 86400; done' >/dev/null 2>&1 &
  echo "ежедневный цикл запущен: PID $!"
  mkdir -p "$HOME/.termux/boot"
  cat > "$HOME/.termux/boot/kord-daily-collector.sh" <<'BEOF'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
nohup bash -c 'W="$HOME/ефрсб-разведка"; while true; do KORD_AUTO=1 bash "$W/сборщик-ежедневный.sh" >/dev/null 2>&1; sleep 86400; done' >/dev/null 2>&1 &
BEOF
  chmod +x "$HOME/.termux/boot/kord-daily-collector.sh"
  echo "boot-скрипт положен (нужен Termux:Boot)"
fi

echo "== 1199: конец =="
