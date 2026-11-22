#!/bin/bash
# Veröffentlicht die Studio-Website auf https://hshim10.github.io/R-K8/
# (GitHub Pages — Dateien liegen im Repo-Root, nicht in docs/).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

bash scripts/prepare_site.sh

PAGES_REPO="${PAGES_REPO:-https://github.com/Hshim10/R-K8.git}"
DEPLOY_DIR="$ROOT/.pages-deploy/repo"
ICONS=(icon-rk8.png icon-ahaaa.png icon-oops.png icon-power.png icon-super-punchy-man.png)

rm -rf "$ROOT/.pages-deploy"
mkdir -p "$DEPLOY_DIR"
cd "$DEPLOY_DIR"

git init -q
git remote add origin "$PAGES_REPO"
git fetch -q origin main
git checkout -q main

# Root-Layout: nur Website + Legal-HTML im Repo-Root.
find . -mindepth 1 -maxdepth 1 ! -name '.git' -exec rm -rf {} +

cp "$ROOT/website/index.html" .
cp "$ROOT/website/styles.css" .
cp "$ROOT/website/impressum.html" .
cp "$ROOT/website/datenschutz.html" .
cp "$ROOT/website/barrierefreiheit.html" .
cp "$ROOT/website/support.html" .
cp "$ROOT/website/privacy-policy.html" .
cp "$ROOT/website/privacy-blattgeist.html" .
cp "$ROOT/website/privacy-ahaaa.html" .
cp "$ROOT/website/privacy-oops.html" .
cp "$ROOT/website/privacy-power.html" .
cp "$ROOT/website/privacy-super-punchy-man.html" .

for optional in app.js locale-packs.js marketing-i18n.js; do
  if [ -f "$ROOT/website/$optional" ]; then
    cp "$ROOT/website/$optional" .
  fi
done

if compgen -G "$ROOT/docs/privacy-policy-"*.html > /dev/null; then
  cp -R "$ROOT/docs/privacy-policy-"*.html .
fi

if [ -d "$ROOT/website/assets" ]; then
  rm -rf assets
  cp -R "$ROOT/website/assets" assets
fi

# App icons: REQUIRED at repo root (matches live GitHub "upload" layout) AND images/
mkdir -p images assets/app-icons
for icon in "${ICONS[@]}"; do
  src=""
  if [ -f "$ROOT/website/$icon" ]; then
    src="$ROOT/website/$icon"
  elif [ -f "$ROOT/website/images/$icon" ]; then
    src="$ROOT/website/images/$icon"
  else
    echo "ERROR: missing $icon" >&2
    exit 1
  fi
  cp -f "$src" "./$icon"
  cp -f "$src" "images/$icon"
  cp -f "$src" "assets/app-icons/$icon"
done

if [ -f "$ROOT/website/assets/hero-neon-hall.jpg" ]; then
  cp "$ROOT/website/assets/hero-neon-hall.jpg" ./hero-neon-hall.jpg
elif [ -f "$ROOT/website/hero-neon-hall.jpg" ]; then
  cp "$ROOT/website/hero-neon-hall.jpg" ./hero-neon-hall.jpg
fi

touch .nojekyll

# Verify HTML points at root icons and files exist
grep -q 'src="icon-power.png"' index.html
test -f icon-power.png
test -f images/icon-power.png

git add -A
if git diff --staged --quiet; then
  echo "Keine Änderungen — Live-Website ist bereits aktuell."
  exit 0
fi

git commit -m "Fix app icon paths for GitHub Pages (root + images/)"

echo "Pushing to $PAGES_REPO ..."
if ! git push origin main; then
  echo
  echo "ERROR: git push failed. Icons are prepared locally in:"
  echo "  $DEPLOY_DIR"
  echo "HTML now uses src=\"icon-….png\" (repo root), which already 200 on live if icons were uploaded."
  echo "Re-run with GitHub auth, or upload updated index.html / support.html / privacy-*.html via GitHub web."
  exit 1
fi

echo
echo "Live-Website aktualisiert:"
echo "  https://hshim10.github.io/R-K8/"
echo "  https://hshim10.github.io/R-K8/icon-power.png"
echo "  https://hshim10.github.io/R-K8/images/icon-power.png"
echo
echo "Hard-reload: Cmd+Shift+R"
