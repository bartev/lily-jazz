#!/usr/bin/env bash
# Compile transcriptions to PDF, skipping files that are already up to date.
#
# Usage:
#   build-transcriptions.sh                 # only stale files (default)
#   build-transcriptions.sh NAME [NAME...]  # named files, always rebuilt
#                                           #   NAME = basename or path, with/without .ly
#   build-transcriptions.sh --all           # everything, always rebuilt
#
# A PDF is stale when it is missing, or older than its .ly file or than
# any shared stylesheet (.ily) it could include.
# Output mirrors the source tree under transcriptions/out/ (git-ignored).

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/transcriptions"
OUT="$SRC/out"
STYLES="$ROOT/plugins/bv-lilyjazz/stylesheets"
ROMAN="$ROOT/plugins/lilypond-roman-numeral-tool"

pdf_for() {
  local rel="${1#"$SRC"/}"
  echo "$OUT/${rel%.ly}.pdf"
}

is_stale() {
  local ly="$1" pdf
  pdf="$(pdf_for "$ly")"
  [[ ! -f "$pdf" || "$ly" -nt "$pdf" ]] && return 0
  [[ -n "$(find "$STYLES" "$ROMAN" -name '*.ily' -newer "$pdf" -print -quit)" ]]
}

build_one() {
  local ly="$1" pdf
  pdf="$(pdf_for "$ly")"
  mkdir -p "$(dirname "$pdf")"
  echo "🎼 $(basename "$ly")"
  lilypond -I "$STYLES" -I "$ROMAN" -o "${pdf%.pdf}" "$ly"
}

find_ly() {
  local name="${1%.ly}"
  if [[ -f "$name.ly" ]]; then
    realpath "$name.ly"
    return
  fi
  local hits
  hits="$(find "$SRC" -path "$OUT" -prune -o -name "$(basename "$name").ly" -print)"
  [[ -n "$hits" ]] || { echo "❌ Not found: $1" >&2; return 1; }
  echo "$hits"
}

all_ly() {
  find "$SRC" -path "$OUT" -prune -o -name '*.ly' -print | sort
}

main() {
  local -a files=()
  local force=0
  if [[ $# -eq 0 ]]; then
    while IFS= read -r f; do files+=("$f"); done < <(all_ly)
  elif [[ "$1" == "--all" ]]; then
    force=1
    while IFS= read -r f; do files+=("$f"); done < <(all_ly)
  else
    force=1
    for n in "$@"; do
      while IFS= read -r f; do files+=("$f"); done < <(find_ly "$n")
    done
  fi

  local built=0
  for f in "${files[@]}"; do
    if [[ $force -eq 1 ]] || is_stale "$f"; then
      build_one "$f"
      built=$((built + 1))
    fi
  done
  echo "✅ Built $built of ${#files[@]} file(s)"
}

main "$@"
