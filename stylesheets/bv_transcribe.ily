%% bv_transcribe.ily -- one-line boilerplate for transcriptions
%%
%% Usage (in a song/phrase .ly file):
%%
%%   \version "2.24.2"
%%   \include "bv_transcribe.ily"
%%
%%   \header {
%%     title      = "Autumn Leaves"
%%     composer   = "Joseph Kosma"
%%     arranger   = "Zoot Sims"          % soloist
%%     instrument = \instrumentTenor
%%     meter      = "120"                % tempo (quarter = N)
%%     transcribed = "Bartev 2026-11"
%%     tagline    = \bvTaglineDateTime
%%     copyright  = "Bartev 2026"
%%   }
%%
%% The \header can come AFTER the include: the Real Book title reads
%% the header fields when the page is typeset, not when this file is
%% read. (realbook_layout.ily reads plain variables at include time,
%% which is why it had to come after `title = ...`.)

\include "jazzchords.ily"
\include "lilyjazz.ily"
\include "jazzextras.ily"
\include "roman_numeral_analysis_tool.ily"
\include "bv_definitions.ily"

%% Staff size 16 fits a full 32-bar chorus per page; use 18 for a head only
#(set-global-staff-size 16)

%% Header field lookup; falls back to `default` when a field is unset
#(define (hdr props key default)
   (chain-assoc-get (symbol-append 'header: key) props default))

#(define-markup-command (real-book-title layout props) ()
   "Real Book style title line built from the \\header fields."
   (let ((title (hdr props 'title ""))
         (composer (hdr props 'composer ""))
         (arranger (hdr props 'arranger ""))
         (instrument (hdr props 'instrument ""))
         (meter (hdr props 'meter ""))
         (transcribed (hdr props 'transcribed "")))
     (interpret-markup layout props
       #{
         \markup \score {
           {
             \override TextScript.extra-offset = #'(0 . -6)
             s^\markup {
               \fill-line {
                 \vcenter {
                   \column {
                     \fontsize #1 \lower #1 \rotate #7
                       \concat { \note { 4 } #1 "=" #meter }
                     \fontsize #3 \rotate #7 #instrument
                   }
                 }
                 \vcenter {
                   \fontsize #7
                   \override #'(thickness . 6)
                   \override #'(offset . 18)
                   \underline #title
                 }
                 \vcenter {
                   \right-column {
                     \fontsize #3 \lower #1 \concat { #composer " " }
                     \fontsize #1 \lower #1 \concat { #arranger " " }
                     \fontsize #1 \lower #1 \concat { #transcribed " " }
                   }
                 }
               }
             }
           }
           \layout {
             \omit Staff.Clef
             \omit Staff.TimeSignature
             \omit Staff.KeySignature
             ragged-right = ##f
             ragged-bottom = ##f
             ragged-last-bottom = ##t
             \override Score.BarLine.transparent = ##t
           }
         }
       #})))

%% \chordTrack melody changes [intro]
%% Repeat `changes` (one chorus) enough times to cover `melody`.
%%   - `intro` (optional, default none): leading music that is not part of
%%     a chorus (pickup, intro bars); its length is skipped in the chords
%%     and subtracted before counting choruses
%%   - warns if the melody does not end on a chorus boundary
%% Example:
%%   \new ChordNames { \chordTrack \melodyAll \chordChanges \introTenor }
chordTrack =
#(define-music-function (melody changes intro)
   (ly:music? ly:music? (ly:music? #f))
   (let* ((len (lambda (m) (if m (ly:moment-main (ly:music-length m)) 0)))
          (ratio (/ (- (len melody) (len intro)) (len changes)))
          (n (ceiling ratio)))
     (if (not (integer? ratio))
         (ly:warning "melody ends mid-chorus; chords padded to ~a choruses" n))
     #{
       #(if intro (skip-of-length intro) (make-music 'SequentialMusic))
       \repeat unfold #n #changes
     #}))

\paper {
  #(set-paper-size "letter")
  indent = 0\mm
  top-margin = 12\mm
  bottom-margin = 10\mm
  left-margin = 14\mm
  right-margin = 14\mm

  ragged-last-bottom = ##t
  ragged-bottom = ##f
  ragged-right = ##f

  bookTitleMarkup = \markup \real-book-title

  markup-system-spacing = #'((basic-distance . 23)
                             (minimum-distance . 8)
                             (padding . 1))

  %% Small title + page number at the top of each page
  oddHeaderMarkup = \markup \fill-line {
    \fromproperty #'header:title
    \if \should-print-page-number \fromproperty #'page:page-number-string
  }
  evenHeaderMarkup = \markup \fill-line {
    \if \should-print-page-number \fromproperty #'page:page-number-string " "
    \fromproperty #'header:title
  }
}

\layout {
  \numericTimeSignature
  \context { \Lyrics \override LyricText.font-name = #"serif" }
  \context {
    \Score
    \override BarNumber.break-visibility = #begin-of-line-visible
    \override BarNumber.font-family = #'jazz
    \override Clef.break-visibility = #'#(#f #f #f)
    \override RehearsalMark.color = #red
    \override RehearsalMark.font-family = #'jazz
    \override RehearsalMark.font-size = #6
    \override SystemStartBar.collapse-height = #1
    rehearsalMarkFormatter = #format-mark-box-alphabet
  }
  \context {
    \Staff
    \clef treble
    \override KeySignature.break-visibility = #'#(#f #f #t)
    \override MultiMeasureRest.expand-limit = 1
  }
  \context {
    \ChordNames
    chordChanges = ##t
    \consists "Percent_repeat_engraver"
    \override ChordName.font-size = #1.5
    \override ChordName.font-family = #'sans
  }
}
