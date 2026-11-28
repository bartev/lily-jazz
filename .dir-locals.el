;;; .dir-locals.el --- Emacs settings for the lily-jazz repo

;; Purpose:
;;   Compile LilyPond scores with this repo's include directories on the
;;   include path (-I), so the .ily files live only in this repo and not in
;;   LilyPond's install directory.  Mirrors the -I flags in
;;   build-transcriptions.sh.
;;
;; How it works:
;;   - Applies only to `LilyPond-mode' buffers under this directory.
;;   - Paths are computed from the location of this file, so it works on any
;;     machine and wherever the repo is cloned.
;;   - `LilyPond-command-alist' builds its commands from
;;     `LilyPond-lilypond-command', so both "LilyPond" and "2PS" get the flags.
;;   - If this file can't be found, falls back to plain "lilypond".
;;
;; To add or remove include directories, edit `dirs' below (paths are
;; relative to the repo root).
;;
;; Notes:
;;   - Emacs asks once per machine to trust the `eval' form.
;;   - Keep this file in the repo root.
;;   - Check the first line of the compile buffer: it should show
;;     `lilypond -I .../stylesheets -I .../lilypond-roman-numeral-tool ...'.

((LilyPond-mode
  . ((eval
      . (setq-local
         LilyPond-lilypond-command
         (let ((root (locate-dominating-file default-directory ".dir-locals.el"))
               (dirs '("stylesheets"
                       "plugins/lilypond-roman-numeral-tool")))
           (if root
               (concat "lilypond"
                       (mapconcat
                        (lambda (dir)
                          (concat " -I "
                                  (shell-quote-argument
                                   (expand-file-name dir root))))
                        dirs
                        ""))
             "lilypond")))))))
