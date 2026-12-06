#!/usr/bin/env bash

# ==============================================================================
# optimize_images.sh
#
# Wandelt alle Bilder (jpg, jpeg, png, tif, tiff) aus ./bilder in WebP um
# (800px & 1600px Breite, Qualität 88), bereinigt Dateinamen (Kleinschreibung,
# Umlaute -> ae/oe/ue/ss, Leerzeichen/Unterstriche -> -) und speichert sie in
# ./bilder/optimized.
#
# Aufruf (immer aus dem Repo-Root ~/zettersfeld/Zettersfeld starten!):
#   ./scripts/optimize_images.sh                     # Originale behalten
#   ./scripts/optimize_images.sh --delete-originals  # Originale danach löschen
#
# Voraussetzung: ffmpeg muss installiert sein.
# ==============================================================================





set -euo pipefail

INPUT_DIR="bilder"
OUTPUT_DIR="bilder/optimized"
WIDTHS=(800 1600)
QUALITY=88
DELETE_ORIGINALS=false

if [[ "${1:-}" == "--delete-originals" ]]; then
  DELETE_ORIGINALS=true
fi

mkdir -p "$OUTPUT_DIR"

slugify() {
  local name="$1"
  name="${name,,}"
  name="${name//ä/ae}"
  name="${name//ö/oe}"
  name="${name//ü/ue}"
  name="${name//ß/ss}"
  name="${name// /-}"
  name="${name//_/-}"
  name="$(echo "$name" | sed -E 's/[^a-z0-9.-]+/-/g; s/-+/-/g; s/^-|-$//g')"
  echo "$name"
}

mapfile -d '' files < <(find "$INPUT_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.tif" -o -iname "*.tiff" \) ! -path "$OUTPUT_DIR/*" -print0)

for input in "${files[@]}"; do
  rel="${input#$INPUT_DIR/}"
  stem="${rel%.*}"
  slug="$(slugify "$stem")"

  for width in "${WIDTHS[@]}"; do
    output="$OUTPUT_DIR/${slug}-${width}.webp"
    ffmpeg -y -hide_banner -loglevel error \
      -i "$input" \
      -vf "scale='min(${width},iw)':-2" \
      -q:v "$QUALITY" \
      "$output"
  done

  if [[ "$DELETE_ORIGINALS" == true && "$input" != "$OUTPUT_DIR"/* ]]; then
    rm -f "$input"
  fi

done

echo "Optimierte Bilder erstellt in: $OUTPUT_DIR"
if [[ "$DELETE_ORIGINALS" == true ]]; then
  echo "Originaldateien wurden gelöscht."
fi
