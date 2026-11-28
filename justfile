_list:
    just --list

# Copy lilyjazz fonts to Lilypond
[group: "setup"]
copy-fonts:
    ./scripts/copy-lilypond-fonts.sh

# Setup everything
[group: "setup"]
setup-all: copy-fonts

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
