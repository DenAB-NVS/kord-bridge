#!/data/data/com.termux/files/usr/bin/bash
# 1232: SWAGGER И СТРУКТУРА СБОРОВ — где лежат guid'ы сообщений.
# 1231 нашёл: swagger.json (спека API) и вечерние сборы сб-москва-full.json,
# сб-мо-full.json. Шаг 1: все пути из swagger. Шаг 2: упоминания sfact в swagger.
# Шаг 3: ключи json в сборах (только имена полей, БЕЗ значений — там личное).
# Шаг 4: ключи с guid в сборах + счётчики; встречаемость топ-3 в сборе (только счёт).
# ~/ефрсб-разведка/
echo "== 1232: swagger и структура сборов =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- все пути из swagger.json --"
grep -oE '"/[a-zA-Z0-9/{}_?=&-]*"' swagger.json | sort -u | head -60
echo "-- sfact в swagger.json --"
grep -oE '.{60}[Ss]fact[a-zA-Z]*.{60}' swagger.json | head -10
echo "-- ключи json в сб-москва-full.json (только имена) --"
grep -oE '"[a-zA-Z]+":' сб-москва-full.json | sort -u | head -30
echo "-- ключи с guid в сборе + счётчики --"
grep -oE '"[a-zA-Z]*[Gg]uid[a-zA-Z]*"' сб-москва-full.json | sort | uniq -c
echo "-- топ-3 в московском сборе (только счёт) --"
N=0
while IFS=";" read -r ball region dt vozr guid rest; do
  N=$((N+1))
  [ "$N" -gt 3 ] && break
  C=$(grep -o "$guid" сб-москва-full.json | wc -l)
  echo "таргет $N: встречается в сб-москва-full $C раз"
done < <(tail -n +2 таргет-профили.csv)
echo "== 1232: конец =="
