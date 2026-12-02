#!/data/data/com.termux/files/usr/bin/bash
# 1235: ИСТОЧНИК SWAGGER И СБОРОВ — где живёт API ЕФРСБ.
# 1234 дал полный набор параметров /v1/messages (BankruptGuid, IncludeContent),
# но servers в спеке пуст — адрес API не указан.
# Грепаем все задания моста на телефоне: какой скрипт качал swagger.json
# и сборы, какие URL вообще использовались. ~/ефрсб-разведка/
echo "== 1235: источник swagger и сборов =="

B="$HOME/kord-bridge/телефон/задания"
if [ ! -d "$B" ]; then
  echo "ОШИБКА: папка заданий не найдена"
  exit 1
fi

echo "-- последние задания в мосту --"
ls "$B" | tail -20
echo "-- скрипты со swagger --"
grep -l "swagger" "$B"/*.sh
echo "-- скрипты с bankrot или /v1/ --"
grep -lE "bankrot|/v1/" "$B"/*.sh
echo "-- все URL во всех заданиях --"
grep -ohE 'https://[a-zA-Z0-9./_?=&-]+' "$B"/*.sh | sort -u | head -30
echo "== 1235: конец =="
