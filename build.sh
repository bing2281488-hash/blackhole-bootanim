#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

INPUT="${INPUT:-$(ls ./*.mp4 input/*.mp4 2>/dev/null | head -1)}"
W="${W:-1220}"
H="${H:-2712}"
FPS="${FPS:-20}"
QUALITY="${QUALITY:-10}"
START="${START:-0}"
DURATION="${DURATION:-22.4}"
CROP="${CROP:-1008:560:36:300}"
MODE="${MODE:-rotate}"   # rotate = на весь экран, fit = полоса по центру

if [ "$MODE" = fit ]; then
  VF="crop=${CROP},fps=${FPS},scale=${W}:-2:flags=lanczos,pad=${W}:${H}:(ow-iw)/2:(oh-ih)/2:black"
else
  VF="crop=${CROP},fps=${FPS},transpose=1,scale=-2:${H}:flags=lanczos,crop=${W}:${H}"
fi

rm -rf work out && mkdir -p work/ba/part0 out
ffmpeg -v error -y -ss "$START" -t "$DURATION" -i "$INPUT" \
  -vf "$VF" \
  -q:v "$QUALITY" -pix_fmt yuvj420p work/ba/part0/%05d.jpg

printf '%s %s %s\np 1 0 part0\n' "$W" "$H" "$FPS" > work/ba/desc.txt
( cd work/ba && zip -0 -qr ../bootanimation.zip desc.txt part0 )

M=work/module
mkdir -p "$M/system/product/media"
cp module/module.prop "$M/"
cp work/bootanimation.zip "$M/system/product/media/bootanimation.zip"
( cd "$M" && zip -qr "../../out/BlackHole-BootAnimation-KSU.zip" . )
cp work/bootanimation.zip out/bootanimation.zip
ls -lh out
