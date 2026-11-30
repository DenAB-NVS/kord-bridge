#!/data/data/com.termux/files/usr/bin/bash
# 1160: ГИС Торги (torgi.gov.ru) — официальный публичный JSON API, проба без ключей.
# API: GET /new/api/public/lotcards/search — параметры dynSubjRF, typeTransaction,
# lotStatus, catCode, byFirstVersion, withFacets, size, sort, page (формат из sutsko89/torgi.gov_parser).
# Ответ — JSON-страница: content[], totalElements, totalPages. Фасеты покажут справочник категорий.
# SSL: сертификаты Минцифры — при ошибке проверки один раз идём с -k (чтение публичных данных).
# Только чтение. Артефакты: ~/ефрсб-разведка/.
echo "== 1160: ГИС Торги — публичный API =="

W="$HOME/ефрсб-разведка"
mkdir -p "$W"; cd "$W" || exit 1
API="https://torgi.gov.ru/new/api/public/lotcards/search"
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

fetch() {
  OUT="$1"; shift
  if curl -s -m 60 -G "$API" "$@" -H "User-Agent: $UA" -H "Accept: application/json" -o "$OUT" && [ -s "$OUT" ] && head -c 1 "$OUT" | grep -q '{'; then
    echo "OK (сертификат проверен)"
    return 0
  fi
  if curl -sk -m 60 -G "$API" "$@" -H "User-Agent: $UA" -H "Accept: application/json" -o "$OUT" && [ -s "$OUT" ]; then
    echo "OK (без проверки сертификата — УЦ Минцифры, только чтение)"
    return 0
  fi
  echo "FAIL"
  return 1
}

echo "--- 1. Москва (77), все категории, свежие ---"
if fetch moskva.json --data-urlencode "dynSubjRF=77" --data-urlencode "byFirstVersion=true" --data-urlencode "withFacets=true" --data-urlencode "size=5" --data-urlencode "sort=firstVersionPublicationDate,desc"; then
  echo "moskva.json: $(wc -c < moskva.json) байт"
  head -c 3000 moskva.json
  echo
fi

echo "--- 2. Московская область (50), продажа ---"
if fetch mo.json --data-urlencode "dynSubjRF=50" --data-urlencode "typeTransaction=sale" --data-urlencode "byFirstVersion=true" --data-urlencode "withFacets=true" --data-urlencode "size=5" --data-urlencode "sort=firstVersionPublicationDate,desc"; then
  echo "mo.json: $(wc -c < mo.json) байт"
  head -c 2000 mo.json
  echo
fi

echo "== 1160: конец =="
