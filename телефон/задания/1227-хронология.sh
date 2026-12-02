#!/data/data/com.termux/files/usr/bin/bash
# 1227: ХРОНОЛОГИЯ ТОП-3 — разведка sfactmessages.
# Берёт топ-3 guid из таргет-профили.csv локально (guid не покидает телефон),
# пробует 4 паттерна sfactmessages на /backend портала с Referer карточки.
# Ответы сохраняет в sfact-N-J.json для разбора. В эхо — только коды и размеры.
# ~/ефрсб-разведка/
echo "== 1227: хронология топ-3 =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

if [ ! -f таргет-профили.csv ]; then
  echo "ОШИБКА: таргет-профили.csv не найден"
  exit 1
fi

UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
N=0
while IFS=";" read -r ball region dt vozr guid rest; do
  N=$((N+1))
  [ "$N" -gt 3 ] && break
  REF="https://fedresurs.ru/entity/person/$guid?code=$guid"
  J=0
  for PAT in "sfactmessages?personGuid=$guid" "sfactmessages?guid=$guid" "sfactmessages?participantGuid=$guid" "sfactmessages?searchString=$guid"; do
    J=$((J+1))
    CODE=$(curl -s -m 20 -o "sfact-$N-$J.json" -w "%{http_code}" \
      -H "Origin: https://fedresurs.ru" \
      -H "Referer: $REF" \
      -H "Accept: application/json, text/plain, */*" \
      -A "$UA" \
      "https://fedresurs.ru/backend/$PAT")
    SZ=$(wc -c < "sfact-$N-$J.json")
    if [ "$CODE" = "200" ] && [ "$SZ" -gt 100 ]; then M="ОТКЛИК"; else M="пусто"; fi
    echo "таргет $N, паттерн $J: HTTP $CODE, $SZ байт ($M)"
  done
done < <(tail -n +2 таргет-профили.csv)
echo "== 1227: конец =="
