#!/data/data/com.termux/files/usr/bin/bash
# 1233: HOST И ПАРАМЕТРЫ /v1/messages ИЗ SWAGGER.
# 1232 показал: swagger.json — спека API ЕФРСБ (bankrupts, messages,
# trade-messages, reports). Читаем: host/basePath/servers (где живёт API),
# параметры GET /v1/messages и /v1/bankrupts (как искать по участнику).
# Публичная спека — в эхо безопасно. ~/ефрсб-разведка/
echo "== 1233: host и параметры messages =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- title / host / basePath / servers --"
grep -oE '"(host|basePath|title)":"[^"]*"' swagger.json | head -5
grep -oE '"servers":\[[^]]*\]' swagger.json | head -c 400
echo ""
echo "-- определение /v1/messages (1200 знаков) --"
grep -oE '"/v1/messages":\{.{0,1200}' swagger.json | head -c 1300
echo ""
echo "-- определение /v1/bankrupts (600 знаков) --"
grep -oE '"/v1/bankrupts":\{.{0,600}' swagger.json | head -c 700
echo ""
echo "-- все имена параметров в спеке --"
grep -oE '"name":"[a-zA-Z]+"' swagger.json | sort -u | head -25
echo "== 1233: конец =="
