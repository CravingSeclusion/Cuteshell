#!/usr/bin/env bash
# Cut the white background out of assets/source/*.jpg and give each a white sticker outline.
set -euo pipefail
cd "$(dirname "$0")/../assets"
mkdir -p stickers
# Line art has gaps in its outline, so the fill needs a tighter tolerance there.
declare -A fuzz=([bunny-heart-frame]=1 [music-player]=1 [bunny-plush]=4 [bunny-sleep]=4 [cloud-b]=4 [notepad]=4)
for f in source/*.jpg; do
    name=$(basename "${f%.jpg}")
    out="stickers/$name.png"
    magick "$f" -alpha set -bordercolor white -border 2 -fuzz "${fuzz[$name]:-12}%" -fill none \
        -draw 'alpha 0,0 floodfill' -shave 2x2 -trim +repage -resize '256x256>' \
        \( +clone -alpha extract -morphology dilate disk:5 -background white -alpha shape \) \
        +swap -background none -compose over -layers merge -bordercolor none -border 6 +repage "$out"
done
# 2.gif ships on a white box; clear it frame by frame.
magick gifs/melody-strawberry.gif -coalesce -alpha set -fuzz 8% -fill none -draw 'alpha 0,0 floodfill' -layers optimize gifs/melody-strawberry.gif

# Tileable fabric textures (pink on transparent; opacity is set in QML).
mkdir -p textures
magick -size 24x24 xc:none -fill '#e88aab66' -draw 'rectangle 0,0 11,23' \
    \( -size 24x24 xc:none -fill '#e88aab66' -draw 'rectangle 0,0 23,11' \) -compose over -composite textures/gingham.png
magick -size 18x18 xc:none -fill '#e88aab' -draw 'circle 4,4 5.4,4' -draw 'circle 13,13 14.4,13' textures/dots.png
