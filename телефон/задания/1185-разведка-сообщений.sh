#!/data/data/com.termux/files/usr/bin/bash
# 1185: РАЗВЕДКА эндпоинта сообщений ЕФРСБ (после 404 на sfactmessages в 1184).
# Греп артефактов 1168-1170 + страница /messages и её JS + проба кандидатов с датами за 14 дней.
# Полный отчёт -> локально/, в stdout — только коды и размеры.
echo "== 1185: разведка эндпоинта сообщений =="
W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
TS=$(date +%F_%H-%M-%S)
OUT="$HOME/kord-echo/локально/ефрсб-разведка-сообщений-$TS.md"
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
D2=$(date +%F)
D1=$(date -d "14 days ago" +%F 2>/dev/null || date -v-14d +%F)
[ -z "$D1" ] && D1="2026-11-17"

{
  echo "# Разведка эндпоинта сообщений ЕФРСБ ($TS)"
  echo "Период для проб: $D1 .. $D2"
  echo
  echo "## 1. Поиск в артефактах разведки 1168-1170"
  ls -la 2>/dev/null | head -25
  echo "### упоминания message в скачанных JS"
  grep -ohE '["'"'"'][^"'"'"']*[Mm]essage[^"'"'"']*["'"'"']' main.js runtime.js *.js 2>/dev/null | sort -u | head -40
  echo "### параметры дат в JS"
  grep -ohE 'dateFrom|dateTo|startDate|endDate|publishDate|datePublish[A-Za-z]*' main.js runtime.js *.js 2>/dev/null | sort | uniq -c
  echo "### все пути /backend/ в JS"
  grep -ohE '/backend/[A-Za-z/]+' main.js runtime.js *.js 2>/dev/null | sort -u | head -30

  echo
  echo "## 2. Страница /messages и её JS"
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" -o messages-page.html -w '%{http_code}' "https://bankrot.fedresurs.ru/messages")
  echo "страница /messages: HTTP $C, $(wc -c < messages-page.html) байт"
  grep -oE '(src|href)="[^"]*\.js[^"]*"' messages-page.html | head -10
  for u in $(grep -oE '(src|href)="[^"]*\.js[^"]*"' messages-page.html | grep -oE '(https?://|/)[^"]*' | head -3); do
    case "$u" in /*) u="https://bankrot.fedresurs.ru$u";; esac
    fn="msgchunk-$(basename "$u" | tr '/?' '__')"
    curl -s -m 60 -b cookies.txt -A "$UA" -o "$fn" "$u" 2>/dev/null
    echo "-- $u: $(wc -c < "$fn" 2>/dev/null) байт"
    grep -ohE '/backend/[A-Za-z/]+' "$fn" 2>/dev/null | sort -u | head -30
    grep -ohE 'dateFrom|dateTo|startDate|endDate|publishDate' "$fn" 2>/dev/null | sort -u
  done

  echo
  echo "## 3. Проба кандидатов с параметрами дат (limit=5)"
  for ep in messages searchMessages messageSearch factmessages bankruptmessages publications messages/search sfactmessages; do
    C=$(curl -s -m 30 -b cookies.txt -A "$UA" -H "Accept: application/json" -H "Referer: https://bankrot.fedresurs.ru/messages" -H "X-Requested-With: XMLHttpRequest" -o "probe-$ep.json" -w '%{http_code}' "$B/$ep?limit=5&offset=0&dateFrom=$D1&dateTo=$D2&regions=45")
    echo "$ep -> HTTP $C, $(wc -c < "probe-$ep.json") байт"
  done
} > "$OUT"

echo "период: $D1..$D2"
grep -E 'HTTP|-> ' "$OUT" | head -25
echo "данные: $(wc -c < "$OUT") байт"
echo "== 1185: конец =="
