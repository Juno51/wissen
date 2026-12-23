#!/bin/zsh
# Veröffentlicht „Brügge Wissen“ auf GitHub Pages (https://juno51.github.io/wissen/).
# Erster Lauf: legt das Repo Juno51/wissen an und schaltet GitHub Pages ein. Spätere Läufe laden nur Änderungen hoch.
# Zugangswort steht in zugangswort.txt (wird nicht hochgeladen); daraus wird der Prüfwert in index.html gesetzt.
set -e
cd "$(dirname "$0")"
WORT="$(head -n1 zugangswort.txt | tr -d '\r\n')"
HASH="$(printf '%s' "$WORT" | shasum -a 256 | cut -d' ' -f1)"
sed -i '' -E "s/const ZUGANG_HASH = \"[^\"]*\";/const ZUGANG_HASH = \"$HASH\";/" index.html
[ -d .git ] || git init -q -b main
git config user.name >/dev/null 2>&1 || git config user.name "Juno51"; git config user.email >/dev/null 2>&1 || git config user.email "juno51@users.noreply.github.com"
git add -A
git commit -q -m "Brügge Wissen $(date +%Y-%m-%d\ %H:%M)" || true
if ! gh repo view Juno51/wissen >/dev/null 2>&1; then
  gh repo create Juno51/wissen --public --source=. --push --description "Brügge Wissen – Telefon-Nachschlagewerk"
  gh api -X POST repos/Juno51/wissen/pages -f build_type=legacy -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 || true
else
  git push -u origin main
fi
echo ""
echo "Fertig. Die App ist in 1–2 Minuten erreichbar unter:"
echo "https://juno51.github.io/wissen/"
echo "Zugangswort: $WORT"
