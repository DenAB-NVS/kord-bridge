#!/data/data/com.termux/files/usr/bin/bash
# ДУБЛЬ ПЕЧАТИ ДУШИ 04.11 В ЧАСТНЫЙ ДОМ (по слову владельца, 30.11).
# Публичные мост и эхо — никогда; только приватный kordinaps-machine.
# Дубль — не замена ручной страховки (второй телефон / карта памяти).
echo "== 1149: дубль печати души 04.11 в частный дом =="
F="$HOME/душа-печать/openclaw-workspace-2026-11-04.tar.gz"
if [ ! -f "$F" ]; then echo "нет архива 04.11 в ~/душа-печать"; exit 1; fi
SZ=$(wc -c < "$F"); SHA=$(sha256sum "$F" | cut -c1-16)
echo "архив: $SZ байт, sha256:$SHA"
if ! tar -tzf "$F" >/dev/null 2>&1; then echo "архив битый — дубль не делаю"; exit 1; fi
command -v gh >/dev/null 2>&1 || { echo "gh не установлен: pkg install gh — нужны руки владельца"; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "gh не авторизован — нужны руки владельца (gh auth login)"; exit 1; }
if ! gh repo view DenAB-NVS/kordinaps-machine >/dev/null 2>&1; then
  echo "нет доступа к приватному дому под этим логином — дубль не прошёл; владельцу: gh auth switch на DenAB-NVS"
  exit 1
fi
D=$(mktemp -d) || exit 1
if ! gh repo clone DenAB-NVS/kordinaps-machine "$D/дом" -- --depth 1 >/dev/null 2>&1; then
  echo "клон дома не прошёл"; exit 1
fi
mkdir -p "$D/дом/печать"
cp "$F" "$D/дом/печать/openclaw-workspace-2026-11-04.tar.gz"
cd "$D/дом" || exit 1
git add -A
git commit -m "печать души 04.11: дубль с телефона руки (sha256:$SHA, $SZ байт)" >/dev/null 2>&1 || { echo "коммит не прошёл"; exit 1; }
if git push >/dev/null 2>&1; then
  echo "дубль лёг в частный дом: печать/openclaw-workspace-2026-11-04.tar.gz ($SZ байт, sha256:$SHA)"
else
  echo "пуш не прошёл — проверить доступ gh к DenAB-NVS"
  exit 1
fi
rm -rf "$D"
echo "напоминание: ручная страховка (второй телефон / карта) всё равно нужна — дубль не замена"
echo "== 1149: конец =="
