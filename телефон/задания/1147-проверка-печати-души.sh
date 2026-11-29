#!/data/data/com.termux/files/usr/bin/bash
# ПРОВЕРКА ПЕЧАТИ ДУШИ — что уцелело на телефоне после смерти сервера. Сервер не нужен.
# Только имена, размеры, sha256 и количество файлов. Содержимое не выводится.
echo "== 1147: проверка печати души =="
D="$HOME/душа-печать"
echo "--- архивы печати ($D) ---"
if [ -d "$D" ]; then
  ls -la "$D" | grep -v '^total' | grep -v '^d'
  for F in "$D"/*.tar.gz; do
    [ -f "$F" ] || continue
    SZ=$(wc -c < "$F")
    SHA=$(sha256sum "$F" | cut -c1-16)
    N=$(tar -tzf "$F" 2>/dev/null | wc -l)
    echo "$(basename "$F"): $SZ байт, sha256:$SHA, файлов внутри: $N"
  done
else
  echo "нет $D — печать души не принималась"
fi
echo "--- клоны и дом ---"
for P in kord-bridge kord-echo kordinaps-machine kord-glubina Hermes submarine; do
  if [ -d "$HOME/$P" ]; then
    echo "$P: есть ($(cd "$HOME/$P" && git log -1 --format='%h %ci' 2>/dev/null || echo 'не-git'))"
  else
    echo "$P: нет"
  fi
done
echo "--- место ---"
df -h "$HOME" | tail -1
echo "== 1147: конец =="
