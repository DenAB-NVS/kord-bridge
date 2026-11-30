#!/data/data/com.termux/files/usr/bin/bash
# 1154: КАНАЛ ЧЕРЕЗ VPN (Нидерланды) — тест и сырая выемка Москвы/МО.
# Владелец включил VPN на зарубежный сервер 30.11 ~22:33. Tor не нужен (гасим для батареи).
# Только чтение. Артефакты: ~/ефрсб-разведка/. Разбор сырых блоков делает Корд из эха.
echo "== 1154: ЕФРСБ через VPN (Нидерланды) =="

W="$HOME/ефрсб-разведка"
mkdir -p "$W"; cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

if pgrep tor >/dev/null 2>&1; then
  pkill tor
  echo "tor остановлен (экономия батареи)"
fi

echo "--- 1. канал ---"
curl -s -m 90 --compressed -H "Accept-Language: ru-RU,ru;q=0.9" -A "$UA" -o vpn.html "https://bankrot.fedresurs.ru/bankrupts"
if [ -s vpn.html ]; then
  N=$(sed 's/<[^>]*>/\n/g' vpn.html | grep -c 'СНИЛС')
  echo "vpn.html: $(wc -c < vpn.html) байт, СНИЛС: $N"
else
  echo "vpn.html пуст — канал не прошёл"
  echo "== 1154: конец =="
  exit 0
fi

echo "--- 2. физлица Москвы и МО (сырые блоки) ---"
sed 's/<[^>]*>/\n/g' vpn.html | sed 's/&nbsp;/ /g' | grep -v '^[[:space:]]*$' > vpn.txt
awk 'BEGIN { RS="Вся информация" } /СНИЛС/ && /Москв/' vpn.txt > moskva-raw.txt
echo "блоков Москвы/МО: $(grep -c 'СНИЛС' moskva-raw.txt)"
head -200 moskva-raw.txt

echo "--- 3. сообщения (намерения) ---"
sleep 2
curl -s -m 90 --compressed -A "$UA" -o msg2.html "https://bankrot.fedresurs.ru/messages"
echo "msg2.html: $(wc -c < msg2.html) байт"
sed 's/<[^>]*>/\n/g' msg2.html | grep -v '^[[:space:]]*$' | head -20

echo "== 1154: конец =="
