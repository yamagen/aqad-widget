#!/bin/sh

set -eu

if [ "$#" -ne 3 ]; then
    echo "Usage: $0 number speaker-A.mp3 speaker-B.mp3"
    exit 1
fi

BASE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

NUMBER="$1"
A="$2"
B="$3"

mkdir -p "$BASE/mp3"

#ffmpeg -i "$A" -i "$B" \
#     -filter_complex \
#     "[1:a]volume=3dB,adelay=500:all=1[b];[0:a][b]concat=n=2:v=0:a=1[out]" \
#     -map "[out]" "$BASE/mp3/$NUMBER.mp3"

ffmpeg -i "$A" -i "$B" \
    -filter_complex \
    "[0:a]loudnorm=I=-18:TP=-1.5:LRA=7[a]; \
     [1:a]loudnorm=I=-18:TP=-1.5:LRA=7,adelay=500:all=1[b]; \
     [a][b]concat=n=2:v=0:a=1[out]" \
    -map "[out]" -ar 48000 "$BASE/mp3/$NUMBER.mp3"




