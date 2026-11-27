;;; .dir-locals.el --- Emacs settings for the lily-jazz repo

;; Purpose:
;;   Compile LilyPond scores with this repo's `stylesheets/' directory on the
;;   include path (-I), so the .ily files live only in this repo and not in
;;   LilyPond's install directory.
;;
;; How it works:
;;   - Applies only to `LilyPond-mode' buffers under this directory.
;;   - The path is computed from the location of this file, so it works on any
;;     machine and wherever the repo is cloned.
;;   - `LilyPond-command-alist' builds its commands from
;;     `LilyPond-lilypond-command', so both "LilyPond" and "2PS" get -I.
;;   - If this file can't be found, falls back to plain "lilypond".
;;
;; Notes:
;;   - Emacs asks once per machine to trust the `eval' form.
;;   - Keep this file in the repo root.
;;   - Check the first line of the compile buffer: it should show
;;     `lilypond -I /path/to/stylesheets ...'.

((LilyPond-mode
  . ((eval
      . (setq-local
         LilyPond-lilypond-command
         (let ((root (locate-dominating-file default-directory ".dir-locals.el")))
           (if root
               (concat "lilypond -I "
                       (shell-quote-argument
                        (expand-file-name "stylesheets" root)))
             "lilypond")))))))
