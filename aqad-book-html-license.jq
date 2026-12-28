def s:
  if . == null then ""
  elif type == "string" then .
  else tostring
  end;

def arr:
  if . == null then []
  elif type == "array" then .
  else [.]
  end;

def items:
  if type == "array" then . else [.] end;

def htmlesc:
  s
  | gsub("&"; "&amp;")
  | gsub("<"; "&lt;")
  | gsub(">"; "&gt;")
  | gsub("\""; "&quot;");

# Convert AQAD ruby notation such as (覚:おぼ) into HTML ruby.
# jq does not use \1, \2 in replacement strings here, so use named captures.
def rubyhtml:
  htmlesc
  | gsub("\\((?<rb>[^():]+):(?<rt>[^():]+)\\)";
         "<ruby>" + .rb + "<rt>" + .rt + "</rt></ruby>");

def attr:
  htmlesc;

def join_safe($sep):
  arr | map(rubyhtml) | join($sep);

def chips($xs):
  $xs | arr | map("<span class=\"chip\">" + (htmlesc) + "</span>") | join("\n");

def section_if($class; $title; $body):
  if ($body | s | length) > 0 then
    "<section class=\"" + $class + "\">\n" +
    "<h2>" + $title + "</h2>\n" +
    $body + "\n" +
    "</section>\n"
  else
    ""
  end;

def dialogue_ja:
  rubyhtml
  | gsub("\\*(?<target>[^*]+)\\*"; "<strong>" + .target + "</strong>")
  | gsub("(?<=」)\\s*(?<speaker>[A-Z])(?=「)"; "<br>" + .speaker);

def dialogue_roman:
  htmlesc
  | gsub("\\*(?<target>[^*]+)\\*"; "<strong>" + .target + "</strong>")
  | gsub("\\s+(?<speaker>[A-Z]):"; "<br>" + .speaker + ":");

def example:
  section_if("example"; "Example";
    "<p class=\"ja\">" + (.["example-ja"] | dialogue_ja) + "</p>\n" +
    "<p class=\"roman\">" + (.["example-roman"] | dialogue_roman) + "</p>\n" +
    "<p class=\"en\">" + (.["example-en"] | htmlesc | gsub("\\s+(?<speaker>[A-Z]):"; "<br>" + .speaker + ":")) + "</p>\n"
  );

def notes:
  (. ["notes-ja"] | rubyhtml) as $ja |
  (. ["notes-en"] | htmlesc) as $en |
  section_if("notes"; "Notes";
#    (if ($ja | length) > 0 then "<p class=\"ja\">" + $ja + "</p>\n" else "" end) +
    (if ($en | length) > 0 then "<p class=\"en\">" + $en + "</p>\n" else "" end)
  );

def item:
  "<article class=\"entry\" id=\"aqad-" + (.number | s | attr) + "\">\n" +
  "<header class=\"entry-header\">\n" +
  "<p class=\"meta\">" + (.date | htmlesc) + " " + (.day | htmlesc) + " / No. " + (.number | s | htmlesc) + " / " + (.index | htmlesc) + "</p>\n" +
  "<h1>" + (.title | htmlesc) + "</h1>\n" +
  "</header>\n" +
  "<main>\n" +
  "<p class=\"expression-ja\">" + (. ["word-ja"] | rubyhtml) + "</p>\n" +
  "<p class=\"kana\">" + (. ["kana-ja"] | htmlesc) + "</p>\n" +
  "<p class=\"roman\">" + (. ["roman-ja"] | htmlesc) + "</p>\n" +
  "<p class=\"expression-en\">" + (. ["word-en"] | htmlesc) + "</p>\n" +
  example +
  notes +
  "</main>\n" +
  "</article>\n";

def css:
"@page {
  size: B5;
  margin: 16mm 14mm 18mm 14mm;
  @bottom-center {
    content: counter(page);
    font-size: 9pt;
    color: #666;
  }
}

@page:first {
  @bottom-center { content: none; }
}

* { box-sizing: border-box; }

body {
  margin: 0;
  font-family: \"Noto Serif CJK JP\", \"Noto Serif JP\", \"Hiragino Mincho ProN\", serif;
  line-height: 1.72;
  color: #222;
  overflow-wrap: anywhere;
}

.cover {
  min-height: 215mm;
  display: flex;
  flex-direction: column;
  justify-content: center;
  break-after: page;
}

.cover {
  text-align: center;
  align-items: center;
}

.cover .sticker {
  display: block;
  width: 90mm;
  max-width: 100%;
  height: auto;
  margin: 8mm auto 4mm;
}

.cover h1 {
  font-size: 28pt;
  line-height: 1.2;
  margin: 0 0 0.25em 0;
}

.cover .subtitle {
  font-size: 13pt;
  margin: 0 0 2em 0;
}

.cover .range {
  font-size: 10pt;
  color: #555;
}

.cover .author {
  font-size: 14pt;
  margin: 2.2em 0 0.4em 0;
}

.cover .license {
  font-size: 9pt;
  color: #555;
  margin-top: 0.4em;
}

.colophon {
  break-before: page;
  min-height: 215mm;
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
  font-size: 9.5pt;
}

.colophon h1 {
  font-size: 16pt;
  border-bottom: 1px solid #aaa;
  padding-bottom: 0.4em;
  margin-bottom: 1em;
}

.colophon dl {
  display: grid;
  grid-template-columns: 16mm 1fr;
  gap: 0.35em 1em;
}

.colophon dt {
  font-weight: 700;
}

.colophon dd {
  margin: 0;
}

.entry {
  break-after: page;
}

.entry-header {
  margin-bottom: 1.2em;
  border-bottom: 1px solid #aaa;
  padding-bottom: 0.7em;
}

.meta {
  font-size: 8.5pt;
  color: #666;
  margin: 0 0 0.4em 0;
  letter-spacing: 0.02em;
}

h1 {
  font-size: 18pt;
  line-height: 1.25;
  margin: 0;
  font-weight: 700;
}

.expression-ja {
  font-size: 23pt;
  line-height: 1.65;
  margin: 0.8em 0 0.25em 0;
}

.kana { font-size: 12pt; margin: 0.1em 0; }

.roman {
  font-size: 10.5pt;
  color: #555;
  margin: 0.1em 0;
  font-style: italic;
}

.expression-en {
  font-size: 14pt;
  line-height: 1.45;
  margin: 0.4em 0 1em 0;
  font-weight: 700;
}

h2 {
  font-size: 10.5pt;
  margin: 1.1em 0 0.35em 0;
  padding-bottom: 0.12em;
  border-bottom: 1px solid #ddd;
  color: #333;
}

p {
  margin: 0.25em 0 0.55em 0;
}

.en {
  font-family: \"TeX Gyre Termes\", \"Noto Serif\", serif;
}

ul {
  margin: 0.2em 0 0.8em 1.2em;
  padding: 0;
}

li {
  margin: 0.25em 0;
}

.chip {
  display: inline-block;
  border: 1px solid #bbb;
  border-radius: 999px;
  padding: 0.05em 0.55em;
  margin: 0 0.25em 0.3em 0;
  font-size: 8.5pt;
  line-height: 1.5;
}

.image {
  margin: 0.8em 0 0.6em 0;
  text-align: center;
}

.image img {
  max-width: 70%;
  max-height: 58mm;
  object-fit: contain;
}

.kanji-index {
  break-before: page;
  column-count: 2;
  column-gap: 8mm;
  font-size: 0.85em;
  counter-reset: kanji;
}

.kanji-index-row {
  margin-bottom: 0;
  line-height: 1.2;
  break-inside: avoid;
  counter-increment: kanji;
}

.kanji-index-row::before {
  content: counter(kanji);
  display: inline-block;
  width: 8mm;
  margin-right: 2mm;
  text-align: right;
  font-size: 0.8em;
  color: #777;
}

.kanji-index h1,
.kanji-index > p {
  column-span: all;
}

.stroke-heading {
  font-size: 1em;
  margin: 0.6em 0 0.2em;
  border-bottom: 0.5pt solid #aaa;
  break-after: avoid;
}

.kanji-index-char {
  display: inline-block;
  width: 8mm;
  font-size: 1.1em;
}

ruby { ruby-position: over; }
rt { font-size: 0.46em; }

@media screen {
  html {
    background: #eee;
  }

  body {
    max-width: 860px !important;
    margin: 2.5rem auto !important;
    padding: 2rem 2.5rem !important;
    box-sizing: border-box !important;
    background: white;
  }

  .cover,
  .entry,
  .colophon {
    box-sizing: border-box !important;
  }
}



";

def author: "Hilofumi Yamamoto, Ph.D.";

def range_text($items):
  ($items | length) as $len |
  if $len > 0 then
    ($items | map(.number | tonumber) | min | tostring) as $first |
    ($items | map(.number | tonumber) | max | tostring) as $last |
    "No. " + $first + "-" + $last + " / " + ($len | tostring) + " entries"
  else
    "No entries"
  end;

def cover($items):
  "<section class=\"cover\">\n" +
  "<h1>A Quiz A Day</h1>\n" +
  "<p class=\"subtitle\">AQAD PDF Book</p>\n" +
  "<p class=\"range\">" + range_text($items) + "</p>\n" +
  "<img class=\"sticker\" src=\"" + (if ($ARGS.named.cover_png // "") != "" then "data:image/png;base64," + ($ARGS.named.cover_png | gsub("\\s"; "")) else "../images/aqadSticker01.png" end) + "\" alt=\"AQAD/J mascot\">\n" +
  "<p class=\"author\">" + (author | htmlesc) + "</p>\n" +
  "</section>\n";

def kanji_index_guide:
"<section class='kanji-index-guide' style='break-before:page;font-size:0.9em'>
<h1>How to Use the Kanji Index</h1>

<p>The Kanji Index is arranged by stroke count.
You do not need to memorize stroke counts or
stroke orders to use AQAD.</p>

<h2>Basic Principles</h2>

<p>The basic writing directions are from left to right
and from top to bottom.</p>

<svg xmlns='http://www.w3.org/2000/svg'
     viewBox='0 0 400 100'
     style='width:100%;height:25mm'>
  <defs>
    <marker id='arrow' markerWidth='5' markerHeight='5'
      refX='4' refY='2.5' orient='auto'>
      <path d='M0 0 L5 2.5 L0 5 Z' fill='#333'/>
    </marker>
  </defs>
  <g fill='none' stroke='#333' stroke-width='3'
     stroke-linecap='round' marker-end='url(#arrow)'>
    <path d='M15 35 H65'/>
    <path d='M120 10 V60'/>
    <path d='M180 10 H215 V60'/>
    <path d='M265 10 V60 H300'/>
  </g>
  <path d='M352 25 L362 38'
        stroke='#333' stroke-width='4'
        stroke-linecap='round'/>
  <g font-size='12' text-anchor='middle' fill='#333'>
    <text x='40' y='85'>1 stroke</text>
    <text x='120' y='85'>1 stroke</text>
    <text x='198' y='85'>1 stroke</text>
    <text x='283' y='85'>1 stroke</text>
    <text x='357' y='85'>1 stroke</text>
  </g>
</svg>

<p>A line or a dot counts as one stroke.
A continuous movement from horizontal to vertical,
or from vertical to horizontal, also counts as
one stroke rather than two.</p>

<h2>Example: 回</h2>

<svg xmlns='http://www.w3.org/2000/svg'
     viewBox='0 0 320 150'
     style='width:100%;height:35mm'>

  <g fill='none' stroke='#333' stroke-width='4'>
    <rect x='25' y='15' width='100' height='100'/>
    <rect x='53' y='43' width='44' height='44'/>
  </g>

  <g transform='translate(165,0)'
     fill='none' stroke-width='4'
     stroke-linecap='round' stroke-linejoin='round'>
    <path d='M25 15 V115' stroke='#333'/>
    <path d='M25 15 H125 V115' stroke='#c44'/>
    <path d='M53 43 V87' stroke='#333'/>
    <path d='M53 43 H97 V87' stroke='#c44'/>
    <path d='M53 87 H97' stroke='#333'/>
    <path d='M25 115 H125' stroke='#333'/>
  </g>

  <g font-size='11' fill='#333'>
    <text x='178' y='25'>1</text>
    <text x='202' y='10'>2</text>
    <text x='207' y='53'>3</text>
    <text x='230' y='38'>4</text>
    <text x='240' y='101'>5</text>
    <text x='240' y='129'>6</text>
  </g>

  <g font-size='12' text-anchor='middle' fill='#333'>
    <text x='75' y='140'>8 geometric edges</text>
    <text x='240' y='140'>6 writing strokes</text>
  </g>
</svg>

<p>A stroke is a unit of writing movement,
not a geometric line segment.</p>

<h2>Reading the Index</h2>

<p style='font-size:1.2em;margin:0.8em 0'>
<span style='font-size:0.7em;color:#777'>4</span>
&#160;&#160; 本 &#160;&#160; 12, <strong>13, 14</strong>
</p>

<p>The number on the left indicates the position
of the kanji in the index. The numbers on the right
refer to AQAD entries. Bold numbers indicate
quiz targets.</p>

<p><em>Stroke counting is a means of finding kanji,
not a learning objective in itself.</em></p>

</section>\n";

def kanji_chars:
  [scan("\\p{Han}")] | unique;

def kanji_index($items):
  [
    $items[] |
    . as $e |
    ($e["example-ja"] // "" | kanji_chars) as $all |
    ($e["example-ja"] // "" |
      [scan("\\*([^*]+)\\*")[]] |
      join("") | kanji_chars) as $targets |
    $all[] as $k |
    {
      kanji: $k,
      strokes: ($strokes[0][$k] // 999),
      number: ($e.number | tonumber),
      target: ($targets | index($k) != null)
    }
  ] |
  group_by(.strokes) |
  map(
    .[0].strokes as $s |
    "<h2 class=\"stroke-heading\">" +
    (if $s == 999 then "Unknown"
     elif $s == 1 then "1 stroke"
     else ($s | tostring) + " strokes"
     end) +
    "</h2>\n" +
    (group_by(.kanji) |
      map(
        .[0].kanji as $k |
        "<div class=\"kanji-index-row\">" +
        "<span class=\"kanji-index-char\">" + $k + "</span>" +
        "<span>" +
        (sort_by(.number) | map(
          (.number | tostring) as $n |
          if .target then
            "<strong>" + $n + "</strong>"
          else
            $n
          end
        ) | join(", ")) +
        "</span></div>\n"
      ) | join(""))
  ) |
  "<section class=\"kanji-index\">\n" +
  "<h1>Kanji Index</h1>\n" +
  "<p>Arranged by stroke count. Bold indicates quiz targets.</p>\n" +
  join("") +
  "</section>\n";


def colophon($items):
  "<section class=\"colophon\">\n" +
  "<h1>Colophon</h1>\n" +
  "<dl>\n" +
  "<dt>Title</dt><dd>A Quiz A Day</dd>\n" +
  "<dt>Author</dt><dd>" + (author | htmlesc) + "</dd>\n" +
  "<dt>Range</dt><dd>" + range_text($items) + "</dd>\n" +
  "<dt>Source</dt><dd>Generated from AQAD JSON data.</dd>\n" +
  "<dt>License</dt><dd>Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)<br>https://creativecommons.org/licenses/by-sa/4.0/</dd>\n" +
  "</dl>\n" +
  "</section>\n";

items | map(select(type == "object" and .number != null)) | sort_by(.number | tonumber) as $items |
"<!doctype html>\n" +
"<html lang=\"ja\">\n" +
"<head>\n" +
"<meta charset=\"utf-8\">\n" +
"<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n" +
"<title>A Quiz A Day</title>\n" +
"<style>\n" + css + "\n</style>\n" +
"</head>\n" +
"<body>\n" +
cover($items) +
($items | map(item) | join("\n")) +
kanji_index_guide +
kanji_index($items) +
colophon($items) +
"<script>\nwindow.addEventListener(\"load\", function () {\n  const number = new URLSearchParams(window.location.search).get(\"number\");\n  if (number && /^[1-9][0-9]*$/.test(number)) {\n    const entry = document.getElementById(\"aqad-\" + number);\n    if (entry) entry.scrollIntoView({ block: \"start\" });\n  }\n});\n</script>\n" +
"\n</body>\n" +
"</html>\n"
