#!/bin/bash
set -euo pipefail

out="build/index.html"

cat > "$out" <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>A Quiz A Day (AQAD)</title>
<style>
body {
  max-width: 860px;
  margin: 2.5rem auto;
  padding: 0 1.5rem;
  font-family: serif;
  line-height: 1.7;
}
h1 {
  line-height: 1.25;
  margin-bottom: 0.3em;
}
.subtitle {
  font-size: 1.15rem;
  color: #555;
  margin-top: 0;
}
.meta {
  margin-top: 1.5rem;
  padding: 1rem 1.2rem;
  background: #f5f5f5;
  border: 1px solid #ddd;
}
table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 1.5rem;
}
th, td {
  border-bottom: 1px solid #ddd;
  padding: 0.55rem 0.35rem;
  text-align: left;
}
th {
  background: #f7f7f7;
}
a {
  text-decoration: none;
}
a:hover {
  text-decoration: underline;
}
.footer {
  margin-top: 2.5rem;
  font-size: 0.9rem;
  color: #555;
}
.code {
  font-family: monospace;
}
</style>
</head>
<body>

<h1>A Quiz A Day (AQAD)</h1>

<p class="subtitle">
An Orderless Approach to Learning Japanese through Daily Quizzes
</p>

<div class="meta">
  <p><strong>Author:</strong> Hilofumi Yamamoto, Institute of Science Tokyo</p>
  <!-- NOT YET RELEASED
  <p><strong>Version:</strong> v1.0.0</p>
  <p><strong>DOI:</strong> <a href="https://doi.org/xx.xxxx/zenodo.xxxxxxxx">xx.xxxx/zenodo.xxxxxxxx</a></p>
  -->
  <p><strong>License:</strong> Creative Commons Attribution 4.0 International (CC BY 4.0)</p>
</div>

<p>
A Quiz A Day (AQAD) is a collection of daily Japanese
quizzes designed to develop familiarity with words
and expressions through contextualized encounters.
Each entry includes an example dialogue, romanization,
English translation, quiz alternatives, and usage notes.
</p>

<p>
The HTML files provide a browser-readable edition. The PDF files provide fixed booklet editions
for citation, archiving, and distribution.
</p>

<table>
  <thead>
    <tr>
      <th>Entries</th>
      <th>HTML</th>
      <th>PDF</th>
    </tr>
  </thead>
  <tbody>
HTML

for html in $(printf '%s\n' build/AQAD-*.html | sort -V); do
  base=$(basename "$html" .html)
  range=${base#AQAD-}
  pdf="${base}.pdf"

  if [[ -f "build/$pdf" ]]; then
    cat >> "$out" <<HTML
    <tr>
      <td>${range}</td>
      <td><a href="${base}.html">Read HTML</a></td>
      <td><a href="${pdf}">Download PDF</a></td>
    </tr>
HTML
  else
    cat >> "$out" <<HTML
    <tr>
      <td>${range}</td>
      <td><a href="${base}.html">Read HTML</a></td>
      <td>PDF not found</td>
    </tr>
HTML
  fi
done

cat >> "$out" <<'HTML'
  </tbody>
</table>

<div class="footer">
<!-- NOT YET RELEASED
  <p>
    Recommended citation:
    Yamamoto, H. (2026).
    <em>A Quiz A Day (AQAD): A Structured Collection of Immediate Expressions in Japanese</em>
    (v1.2.0). Zenodo.
    <a href="https://doi.org/10.5281/zenodo.25285308">https://doi.org/10.5281/zenodo.25285308</a>
  </p>
-->
  <p>
    File naming convention:
    <span class="code">AQAD-001-100.html</span> /
    <span class="code">AQAD-001-100.pdf</span>.
  </p>
</div>

</body>
</html>
HTML

echo "Wrote $out"
