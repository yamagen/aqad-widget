#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "$0")"
mkdir -p build

max=$(
  jq '[.[] | select(type=="object" and .number != null) | (.number | tonumber)] | max' aqad.json
)

if [[ ! "$max" =~ ^[1-9][0-9]*$ ]]; then
  echo "No valid entries in aqad.json" >&2
  exit 1
fi

first=$((((max - 1) / 100) * 100 + 1))
last="$max"
end=$((first + 99))

out=$(printf "AQAD-%03d-%03d" "$first" "$end")

echo "Building ${out}.html"

cover_png=$(mktemp)
trap 'rm -f "$cover_png"' EXIT
base64 -w0 images/aqadSticker01.png >"$cover_png"

jq --argjson first "$first" --argjson last "$last" '
  [
    .[]
    | select(type == "object")
    | select(.number != null)
    | select((.number | tonumber) >= $first and (.number | tonumber) <= $last)
  ]
  | sort_by(.number | tonumber)
' aqad.json | jq -r \
  --rawfile cover_png "$cover_png" \
  --slurpfile strokes kanji-strokes.json \
  -f aqad-book-html-license.jq >"build/${out}.html"

echo "Building ${out}.pdf"

npx --offline @vivliostyle/cli build "build/${out}.html" \
  -s B5 \
  -o "build/${out}.pdf" \
  --timeout 900

./make-index.sh
cp "build/${out}.pdf" AQAD-latest.pdf

echo "Done: build/${out}.html"
echo "Done: build/${out}.pdf"
echo "Done: AQAD-latest.pdf"
