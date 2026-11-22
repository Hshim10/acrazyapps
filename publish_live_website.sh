#!/bin/bash
# Veröffentlicht die Studio-Website auf https://hshim10.github.io/R-K8/
# (GitHub Pages — Dateien liegen im Repo-Root, nicht in docs/).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

bash scripts/prepare_site.sh

PAGES_REPO="${PAGES_REPO:-https://github.com/Hshim10/R-K8.git}"
DEPLOY_DIR="$ROOT/.pages-deploy/repo"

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

# Optional leftovers (older pages / i18n).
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

# App icons are required — fail loudly if missing (live HTML 404 was caused by silent skip).
if [ ! -d "$ROOT/website/images" ]; then
  echo "ERROR: $ROOT/website/images missing — cannot publish without app icons" >&2
  exit 1
fi
rm -rf images
cp -R "$ROOT/website/images" images
for icon in icon-rk8.png icon-ahaaa.png icon-oops.png icon-power.png icon-super-punchy-man.png; do
  if [ ! -f "images/$icon" ]; then
    echo "ERROR: deploy missing images/$icon" >&2
    exit 1
  fi
done
# Mirror under assets/app-icons as well (backup path)
mkdir -p assets/app-icons
cp -f images/icon-*.png assets/app-icons/

# Optional hero art (legacy arcade page).
if [ -f "$ROOT/website/assets/hero-neon-hall.jpg" ]; then
  cp "$ROOT/website/assets/hero-neon-hall.jpg" ./hero-neon-hall.jpg
elif [ -f "$ROOT/website/hero-neon-hall.jpg" ]; then
  cp "$ROOT/website/hero-neon-hall.jpg" ./hero-neon-hall.jpg
fi

touch .nojekyll

git add -A
if git diff --staged --quiet; then
  echo "Keine Änderungen — Live-Website ist bereits aktuell."
  exit 0
fi

git commit -m "Fix studio app icons deploy (images/ + assets/app-icons)"
git push origin main

echo
echo "Live-Website aktualisiert:"
echo "  https://hshim10.github.io/R-K8/"
echo "  https://hshim10.github.io/R-K8/images/icon-power.png"
echo "  https://hshim10.github.io/R-K8/privacy-power.html"
echo
echo "Hinweis: GitHub Pages braucht oft 1–2 Minuten. Danach Cmd+Shift+R im Browser."
