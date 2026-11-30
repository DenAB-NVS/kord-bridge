#!/data/data/com.termux/files/usr/bin/bash
# 1153: TOR-КАНАЛ К ЕФРСБ — подъём tor, bootstrap, тест, и если жив — выемка Москвы/МО.
# Владелец установил tor 30.11 ~22:15 (pkg install tor). Задание само поднимет и проверит.
# Только чтение. В дом не пишет. Артефакты: ~/ефрсб-разведка/.
echo "== 1153: Tor-канал к ЕФРСБ =="

W="$HOME/ефрсб-разведка"
mkdir -p "$W"; cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

echo "--- 1. tor установлен? ---"
if command -v tor >/dev/null 2>&1; then
  tor --version | head -1
else
  echo "tor НЕ установлен — стоп (нужен pkg install tor)"
  echo "== 1153: конец =="
  exit 0
fi

echo "--- 2. tor работает? ---"
if pgrep tor >/dev/null 2>&1; then
  echo "tor уже работает (PID: $(pgrep tor | head -1))"
else
  echo "tor спит — поднимаю с логом"
  tor > "$HOME/tor.log" 2>&1 &
fi

echo "--- 3. bootstrap (до 90 сек) ---"
for i in 1 2 3 4 5 6 7 8 9; do
  sleep 10
  B=$(grep "Bootstrapped" "$HOME/tor.log" 2>/dev/null | tail -1)
  echo "проверка $i: ${B:-лог пуст}"
  case "$B" in *"Bootstrapped 100%"*) break;; esac
done

echo "--- 4. канал к ЕФРСБ через socks5h://127.0.0.1:9050 ---"
curl -s -m 120 --compressed -x socks5h://127.0.0.1:9050 -A "$UA" -o tor.html "https://bankrot.fedresurs.ru/bankrupts"
if [ -s tor.html ]; then
  N=$(sed 's/<[^>]*>/\n/g' tor.html | grep -c 'СНИЛС')
  echo "tor.html: $(wc -c < tor.html) байт, СНИЛС: $N"
else
  N=0
  echo "tor.html пуст — канал не прошёл"
fi

if [ "$N" -gt 0 ] 2>/dev/null; then
  echo "--- 5. ВЫЕМКА: физлица Москвы и МО ---"
  sed 's/<[^>]*>/\n/g' tor.html | sed 's/&nbsp;/ /g' | grep -v '^[[:space:]]*$' > tor.txt
  awk 'BEGIN { RS="Вся информация" }
  /СНИЛС/ && /Москв/ {
    n = split($0, L, "\n"); fio=""; inn=""; sn=""; st=""; dt=""; delo=""; si=0
    for (i=1; i<=n; i++) {
      t=L[i]; gsub(/^[ \t]+|[ \t\r]+$/, "", t)
      if (t=="") continue
      if (fio=="") { fio=t; continue }
      if (t ~ /^ИНН /) { sub(/^ИНН /, "", t); inn=t }
      if (t ~ /^СНИЛС /) { sub(/^СНИЛС /, "", t); sn=t; si=i }
      if (t ~ /^[0-9][0-9]\.[0-9][0-9]\.[0-9][0-9][0-9][0-9]$/ && dt=="") dt=t
      if (t ~ /^А[0-9][0-9]-[0-9]+\/[0-9][0-9][0-9][0-9]$/) delo=t
    }
    for (j=si+1; j<=n; j++) {
      t=L[j]; gsub(/^[ \t]+|[ \t\r]+$/, "", t)
      if (t=="" || t=="нет данных") continue
      st=t; break
    }
    if (st=="") st="нет данных"
    print fio ";" inn ";" sn ";" st ";" dt ";" delo
  }' tor.txt > tor-moskva.csv
  echo "физлиц Москвы/МО: $(wc -l < tor-moskva.csv)"
  cat tor-moskva.csv
  echo "--- статусы ---"
  for S in "Реализация имущества" "Реструктуризация долгов" "Производство по делу завершено"; do
    echo "«$S»: $(grep -c "$S" tor-moskva.csv)"
  done
  echo "--- 6. сообщения о намерениях через tor ---"
  sleep 2
  curl -s -m 120 --compressed -x socks5h://127.0.0.1:9050 -A "$UA" -o msg.html "https://bankrot.fedresurs.ru/messages"
  echo "msg.html: $(wc -c < msg.html) байт"
  sed 's/<[^>]*>/\n/g' msg.html | grep -v '^[[:space:]]*$' | head -20
else
  echo "tor-канал списка не дал: либо bootstrap не дошёл (см. шаг 3), либо выход ЕФРСБ заблокировал — следующий шаг: мосты obfs4"
fi

echo "== 1153: конец =="
