\version "2.24.2"

\include "bv_transcribe.ily"

\header {
  title = "Autumn Leaves"
  composer = "Joseph Kosma"
  arranger = "Zoot Sims"
  instrument = \instrumentTenor
  meter = "TODO - tempo"
  transcribed = "Bartev 2026-11"
  tagline = \bvTaglineDateTime
  copyright = "Bartev 2026"
}

global = {
  %% \tempo 4=TODO
  \time 4/4
  \key a \minor
}

%% ---------------------------------------------------------------
%% Chord changes (A minor, relative major = C)
%% Form: A A B C (32 bars)
%% NOTE: standard changes entered from memory -- check the ending
%% (last 2 bars) and any substitutions against Zoot's recording.
%% ---------------------------------------------------------------
chordsA = \chordmode {
  d1:m7 | g:7 | c:maj7 | f:maj7 |
  b:m7.5- | e:7 | a:m | a:m |
}

chordsB = \chordmode {
  b1:m7.5- | e:7 | a:m | a:m |
  d1:m7 | g:7 | c:maj7 | f:maj7 |
}

chordsC = \chordmode {
  b1:m7.5- | e:7 | a:m | a:m |
  b1:m7.5- | e:7 | a:m | f2:7 e:7 |
}

chordChanges = \chordmode {
  \blueChord { \chordsA }   % A (8 bars)
  \blueChord { \chordsA }   % A (8 bars)
  \greenChord { \chordsB }  % B (8 bars)
  \redChord { \chordsC }    % C (8 bars)
}

%% ---------------------------------------------------------------
%% Head -- TODO: enter melody (not entered; verify by ear / lead sheet)
%% ---------------------------------------------------------------
introTenor = \relative c' {
  \partial 4
  r4
}

melodyHead = \relative c'' {
  \bar "||"
  \markRedBox "Head"
  \timestop "0:00"
  \comp 8 \break
  \comp 8 \break
  \comp 8 \break
  \comp 8 \break
}

%% ---------------------------------------------------------------
%% Solo -- one chorus = 32 bars = 4 lines of 8 bars
%% Add \timestop at the start of each line.
%% ---------------------------------------------------------------
melodySolo = \relative c'' {
  \bar "||"
  \markRedBox "Solo 1"
  \timestop "0:00"
  \comp 8 \break
  \comp 8 \break
  \comp 8 \break
  \comp 8 \break
  \bar "||"

  \markRedBox "Solo 2"
  \comp 8 \break
  \comp 8 \break
  \comp 8 \break
  \comp 8 \break
  \bar "||"
}

melodyAll = { \introTenor \melodyHead \melodySolo }

\score {
  <<
    \new ChordNames { \chordTrack \melodyAll \chordChanges \introTenor }
    \new Voice = soloist { \global \melodyAll }
  >>
}
