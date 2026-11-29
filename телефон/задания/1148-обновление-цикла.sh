#!/data/data/com.termux/files/usr/bin/bash
# ОБНОВЛЕНИЕ ЦИКЛА ДО v4 — автоматическая печать руки (раз в 3 дня).
echo "== 1148: обновление цикла до v4 =="
if [ ! -f "$HOME/kord-bridge/kord-cikl.sh" ]; then
  echo "нет $HOME/kord-bridge/kord-cikl.sh — сначала свежий клон моста"; exit 1
fi
cp "$HOME/kord-bridge/kord-cikl.sh" "$HOME/kord-cikl.sh"
if bash -n "$HOME/kord-cikl.sh"; then
  echo "синтаксис цикла v4 в порядке"
else
  echo "ОШИБКА СИНТАКСИСА — вернуть прошлую версию из git-истории моста"; exit 1
fi
grep -q "АВТОМАТИЧЕСКАЯ ПЕЧАТЬ РУКИ" "$HOME/kord-cikl.sh" \
  && echo "печать встроена: раз в 3 дня, ~/печать-руки, ротация 7" \
  || echo "ВНИМАНИЕ: блок печати не найден"
echo "цикл подхватит v4 на следующем витке (≤30 секунд); первая авто-печать пойдёт в первом же витке v4"
echo "== 1148: конец =="
