#!/data/data/com.termux/files/usr/bin/bash
# 1269: ЖИВАЯ ПРОБА ЛЕНТЫ ПУБЛИКАЦИЙ КАРТОЧКИ ЧЕЛОВЕКА.
# 1268: persons.backendUrl.common="persons"; 1240: /backend/
# persons/<guid>. Пробуем /backend/persons/<guid>/publications
# (и запасной /persons/...) с offset=0&limit=10.
# GUID берём из локальных файлов и НЕ печатаем в эхо. Ответ
# целиком — локально в лента-проба.json; в эхо только код,
# размер и имена полей без значений.
# ~/ефрсб-разведка/
echo "== 1269: проба ленты публикаций =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
P_HOST="https://fedresurs.ru"

GUID=$(grep -ohE 'persons?/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}' *.txt *.json *.md 2>/dev/null | grep -oE '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}' | sort -u | head -1)

if [ -z "$GUID" ]; then
  echo "guid карточки человека в локальных файлах не найден"
else
  echo "guid найден (скрыт), длина ${#GUID}"
  for BASE in backend/persons persons; do
    C=$(curl -sL -m 60 -A "$UA" -H "Accept: application/json" \
      -H "Referer: $P_HOST/entity/person" -o лента-проба.json \
      -w "%{http_code}" "$P_HOST/$BASE/$GUID/publications?offset=0&limit=10")
    echo "$BASE/publications: HTTP $C, $(wc -c < лента-проба.json) байт"
    if [ "$C" = "200" ] && head -c 1 лента-проба.json | grep -q '{'; then
      echo "-- имена полей ответа (без значений) --"
      grep -ohE '"[a-zA-Z]+":' лента-проба.json | sort -u | head -25
      break
    fi
    sleep 1
  done
fi
echo "== 1269: конец =="
