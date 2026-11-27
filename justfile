_list:
    just --list

# Create symlinks of stylesheets to the Lilypond homebrew install location
[group: "setup"]
link-styles:
    ./scripts/link-lilypond-styles.sh

# Clear the symlinks from the bv-lilyjazz->Lilypond directory
[group: "setup"]
clean-links:
    ./scripts/clean-lilypond-links.sh

# Copy lilyjazz fonts to Lilypond
[group: "setup"]
copy-fonts:
    ./scripts/copy-lilypond-fonts.sh

# Copy the roman number analysist tool to Lilypond
[group: "setup"]
copy-roman-tool:
    ./scripts/copy-roman-tool.sh

# Setup everything
[group: "setup"]
setup-all: link-styles clean-links copy-fonts copy-roman-tool

# show available fonts
show-fonts:
    lilypond -dshow-available-fonts

# Build transcriptions/out/ PDFs: no args = stale only; `just build NAME` = that file
[group: "build"]
build *names:
    ./scripts/build-transcriptions.sh {{names}}

# Rebuild every transcription
[group: "build"]
build-all:
    ./scripts/build-transcriptions.sh --all

# Copy built transcription PDFs to iCloud
[group: "build"]
publish:
    mkdir -p ~/Documents/ljv-pdfs
    rsync -a --include='*/' --include='*.pdf' --exclude='*' transcriptions/out/ ~/Documents/ljv-pdfs/transcriptions/

alias all := setup-all
alias ls := link-styles
