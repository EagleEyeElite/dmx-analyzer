#!/bin/bash
# Builds Cover_Bachelorarbeit.pdf (hardcover front, black = foil) and Cover_Vorschau.png, a
# preview as chosen at the shop: silver foil on a black board. Needs macOS (Avenir Next), a
# TeX installation with LuaLaTeX and, for the preview, poppler + ImageMagick (Homebrew).
export PATH="/Library/TeX/texbin:/usr/local/texlive/2026/bin/universal-darwin:/opt/homebrew/bin:${PATH:-/usr/bin:/bin}"
cd "$(dirname -- "$0")" || exit 1
# fixed creation date (the day the cover was made), so a rebuild is byte-identical
export SOURCE_DATE_EPOCH=1797336000 FORCE_SOURCE_DATE=1
# twice: the overlay's page anchors are only known from the second run on
for run in 1 2; do
  lualatex -interaction=nonstopmode -jobname=Cover_Bachelorarbeit cover.tex >/dev/null 2>&1 || exit 1
done
rm -f Cover_Bachelorarbeit.aux Cover_Bachelorarbeit.log
# -strip/exclude-chunk: no timestamps in the PNG, so it only changes when the cover does
if command -v pdftoppm >/dev/null && command -v magick >/dev/null; then
  tmp=$(mktemp -d)
  pdftoppm -r 60 -png -singlefile Cover_Bachelorarbeit.pdf "$tmp/c"
  magick "$tmp/c.png" -colorspace gray -negate \( -size 1x2 gradient:"#1c1c1c-#c4c7ca" \) -clut \
    -bordercolor white -border 12 +repage \
    -strip -define png:exclude-chunk=date,time Cover_Vorschau.png
  rm -rf "$tmp"
else
  echo "pdftoppm/magick not found: Cover_Vorschau.png not updated" >&2
fi
