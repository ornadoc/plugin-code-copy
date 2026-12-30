#!/usr/bin/env bash
# Self-test: builds a small site with the code-copy plugin and checks the pages.
# With Chrome (or $ORNA_CHROME), it also clicks a button.
#   ORNA=/path/to/orna (default: orna on PATH)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
orna="${ORNA:-orna}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export ORNA_PLUGINS="$tmp/plugins"
unset ORNA_CONFIG
"$orna" plugin add "$here" >/dev/null

mkdir -p "$tmp/site/docs"
printf '# Home\n\n```go\nfmt.Println("a<b")\nx := 1\n```\n\n```\nplain\n```\n\nInline `code`.\n' >"$tmp/site/index.orna"
printf '# Guide\n' >"$tmp/site/docs/guide.orna"
"$orna" build "$tmp/site" -o "$tmp/dist" 2>"$tmp/log" || { cat "$tmp/log" >&2; exit 1; }
"$orna" build "$tmp/site/index.orna" -o "$tmp/dist/single.html" >/dev/null 2>&1

fail=0
expect() { grep -qF -- "$2" "$tmp/$1" || { echo "FAIL $1: missing $2" >&2; fail=1; }; }
reject() { ! grep -qF -- "$2" "$tmp/$1" || { echo "FAIL $1: has $2" >&2; fail=1; }; }
expect dist/index.html 'document.querySelectorAll("pre>code")'
expect dist/docs/guide.html 'document.querySelectorAll("pre>code")'
reject dist/single.html 'code-copy'

chrome="${ORNA_CHROME:-$(command -v google-chrome chromium chrome-headless-shell | head -n 1 || true)}"
if [[ -n "$chrome" ]]; then
  # A stand-in clipboard: a headless browser has no real one. The click runs after the plugin's own listener.
  sed 's#<head>#<head><script>Object.defineProperty(navigator,"clipboard",{value:{writeText:function(t){document.documentElement.dataset.copied=JSON.stringify(t);return Promise.resolve()}}});addEventListener("load",function(){document.querySelector(".code-copy>button").click()})</script>#' \
    "$tmp/dist/index.html" >"$tmp/dist/click.html"
  "$chrome" --headless --no-sandbox --disable-gpu --user-data-dir="$tmp/chrome" --virtual-time-budget=1000 --dump-dom "file://$tmp/dist/click.html" >"$tmp/dom.html" 2>/dev/null
  expect dom.html 'data-copied="&quot;fmt.Println(\&quot;a&lt;b\&quot;)\nx := 1&quot;"'
  expect dom.html '>Copied</button>'
  [[ $(grep -o '<div class="code-copy">' "$tmp/dom.html" | wc -l) -eq 2 ]] || { echo "FAIL not one button per code block" >&2; fail=1; }
else
  echo "no Chrome: the click was not tested" >&2
fi

((fail == 0)) && echo "ok code-copy"
exit "$fail"
