#!/data/data/com.termux/files/usr/bin/bash
# 1234: SWAGGER ФЛЭТ — сплющить и перегрепать.
# 1233 дал пустоту: swagger.json расплён с пробелами и переносами —
# шаблоны без пробелов и греп через переносы не сработали.
# Лечение: tr -d ' \n\t' в одну строку, затем те же грепы по св-флэт.json.
# Публичная спека — в эхо безопасно. ~/ефрсб-разведка/
echo "== 1234: swagger флэт =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

tr -d ' \n\t' < swagger.json > св-флэт.json
echo "сплющено: $(wc -c < св-флэт.json) байт, строк: $(wc -l < св-флэт.json)"

echo "-- title / host / basePath --"
grep -oE '"(host|basePath|title)":"[^"]*"' св-флэт.json | head -5
echo "-- servers --"
grep -oE '"servers":\[[^]]*\]' св-флэт.json | head -c 400
echo ""
echo "-- определение /v1/messages (1200 знаков) --"
grep -oE '"/v1/messages":\{.{0,1200}' св-флэт.json | head -c 1300
echo ""
echo "-- определение /v1/bankrupts (600 знаков) --"
grep -oE '"/v1/bankrupts":\{.{0,600}' св-флэт.json | head -c 700
echo ""
echo "-- все имена параметров в спеке --"
grep -oE '"name":"[a-zA-Z]+"' св-флэт.json | sort -u | head -25
echo "== 1234: конец =="
