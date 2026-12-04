#!/usr/bin/env bash
# Build the seminar website from the .qmd sources in the parent (seminar) repo.
# This repo lives there as the `website/` submodule; output goes to docs/.
set -euo pipefail
cd "$(dirname "$0")"

# copy a source file, dropping the `format:` block (PDF settings) from its YAML header
copy() {
  awk 'NR == 1 { print; yaml = 1; next }
       yaml && /^---$/ { yaml = 0 }
       yaml && /^format:/ { skip = 1; next }
       skip && /^[[:space:]]/ { next }
       { skip = 0; print }' "$1" > "$2"
}

copy ../representation-learning-announcement.qmd index.qmd
copy ../representation-learning-schedule.qmd schedule.qmd
copy ../course-materials/representation-comparison-primer.qmd primer.qmd
copy ../course-materials/concept-glossary.qmd glossary.qmd

quarto render
touch docs/.nojekyll

# Slide decks (self-contained revealjs HTML), linked from the schedule.
# The decks in the seminar repo carry speaker notes with prompts and answer keys.
# The public copies are rendered without them (strip-notes.lua), and the build
# fails if a note block is left in docs/slides/.
mkdir -p docs/slides
filter="$PWD/strip-notes.lua"
deck() {  # deck <source dir> <qmd file> <name of the public deck>
  (cd "../$1" && quarto render "$2" --lua-filter "$filter" -o "${2%.qmd}-public.html")
  mv "../$1/${2%.qmd}-public.html" "docs/slides/$3.html"
}
deck course-materials kickoff-slides.qmd kickoff
deck course-materials/intro-slides slides.qmd intro
deck session-01 slides.qmd meeting-1
deck session-02 slides.qmd meeting-2
deck session-03 slides-balestriero-lecun.qmd meeting-3
deck session-04 slides.qmd meeting-4
deck session-05 slides.qmd meeting-5
deck session-06 slides.qmd meeting-6

if grep -lE '<aside[^>]*class="[^"]*notes' docs/slides/*.html; then
  echo "Speaker notes found in the decks listed above: not publishable." >&2
  exit 1
fi
