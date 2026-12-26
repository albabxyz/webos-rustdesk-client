#!/usr/bin/env bash
# Subset embedded TTF fonts to the glyphs used by RustCouch's TV UI.
# fontdue eagerly parses every glyph outline in a TTF into heap vectors on startup,
# so reducing DejaVuSans (6k+ glyphs) and Inter (~2.8k glyphs) to Latin + UI symbols
# cuts idle heap memory dramatically on 1.2 GB webOS TV Lite devices.
set -euo pipefail

FONT_DIR="crates/rdtv-app/assets/fonts"
if command -v pyftsubset >/dev/null 2>&1; then
    SUBSET=(pyftsubset)
elif command -v fonttools >/dev/null 2>&1; then
    SUBSET=(fonttools subset)
elif python3 -c "import fontTools.subset" >/dev/null 2>&1; then
    SUBSET=(python3 -m fontTools.subset)
else
    echo "error: fonttools subsetter not found (install python3-fonttools or pip install fonttools)" >&2
    exit 1
fi

UNICODES="U+0020-007E,U+00A0-017F,U+2000-206F,U+20AC,U+2190-21FF,U+2200-22FF,U+2300-23FF,U+25A0-25FF,U+2600-26FF,U+2700-27BF"

for f in Inter-Regular.ttf Inter-SemiBold.ttf DejaVuSans.ttf DejaVuSans-Bold.ttf; do
    src="$FONT_DIR/$f"
    tmp="$FONT_DIR/.$f.subset"
    before=$(wc -c < "$src")
    "${SUBSET[@]}" "$src" \
        --unicodes="$UNICODES" \
        --name-IDs='*' \
        --layout-features='kern,liga,calt,tnum' \
        --no-hinting \
        --desubroutinize \
        --output-file="$tmp"
    mv "$tmp" "$src"
    after=$(wc -c < "$src")
    echo "subset $f: ${before} -> ${after} bytes"
done
