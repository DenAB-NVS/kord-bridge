#!/data/data/com.termux/files/usr/bin/bash
# 1181: СТОП зеркала (цикл + автозапуск), карантин замаскированных копий,
# поиск и восстановление оригиналов по целям старых симлинков из git-истории.
echo "== 1181: стоп зеркала и поиск оригиналов =="

# 1) останавливаем цикл автосинхронизации
pkill -f "kord-эхо-локально" 2>/dev/null && echo "цикл остановлен" || echo "цикл не найден"

# 2) убираем автозапуск после перезагрузки (в карантин)
mkdir -p "$HOME/kord-echo/карантин"
mv "$HOME/.termux/boot/kord-echo-mirror.sh" "$HOME/kord-echo/карантин/" 2>/dev/null && echo "boot-скрипт в карантине" || echo "boot-скрипта нет"

# 3) замаскированные копии -> карантин; зеркало в проводнике очищаем
for f in "$HOME"/kord-echo/локально/*.md; do
  [ -f "$f" ] && mv "$f" "$HOME/kord-echo/карантин/$(basename "$f")"
done
rm -f "$HOME/storage/shared/kord-эхо-локально"/*.txt 2>/dev/null && echo "зеркало в проводнике очищено"

echo "--- цели старых симлинков из git-истории + восстановление оригиналов ---"
cd "$HOME/kord-echo" || exit 1
for f in 2026-12-01_01-49-05 2026-12-01_01-52-54 2026-12-01_01-55-59 2026-12-01_02-07-12; do
  tgt=$(git show "eb9f2d11:эхо/$f.md" 2>/dev/null | head -1)
  echo "$f -> цель: ${tgt:-не найдена}"
  if [ -n "$tgt" ]; then
    src=""
    if [ -f "$tgt" ]; then src="$tgt"; fi
    if [ -z "$src" ] && [ -f "$HOME/kord-echo/$tgt" ]; then src="$HOME/kord-echo/$tgt"; fi
    if [ -z "$src" ] && [ -f "$HOME/$tgt" ]; then src="$HOME/$tgt"; fi
    if [ -n "$src" ]; then
      cp "$src" "$HOME/kord-echo/локально/$f.оригинал.md" && echo "ОРИГИНАЛ СОЗДАН: локально/$f.оригинал.md"
    else
      echo "цель недоступна: $tgt"
    fi
  fi
done

echo "--- итог в локально/ ---"
ls -l "$HOME/kord-echo/локально"
echo "== 1181: конец =="
