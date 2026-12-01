;;; nex-font.el --- Font preference resolution -*- lexical-binding: t; -*-
;;; Commentary:
;; Picks the first installed family from `nex-font-preferences' and
;; sets it on the `default' face. Order is preference, first wins.
;;; Code:


;;; nex-font.el --- Font preference -*- lexical-binding: t; -*-
;;; Code:

(defvar nex-font-preferences
  '("Linux Biolinum" "Linux Libertine" "Liberation Mono" "Terminus")
  "Font families in preference order. First installed wins.")

(defvar nex-font-families
  (mapcar #'downcase (font-family-list))
  "Cached, lowercased font families. Computed once at load.")

(defun nex-font-available-p (family)
  "Non-nil if FAMILY is installed (case-insensitive)."
  (let ((want (downcase family)))
    (seq-some (lambda (f) (string= (downcase f) want))
              (font-family-list))))

(defun nex-font-pick ()
  "Return first family in `nex-font-preferences' that is installed."
  (seq-find #'nex-font-available-p nex-font-preferences))

(if window-system
    (let ((family (nex-font-pick)))
      (when family
        (set-face-attribute 'default nil :family family)
        (nex-log 4 "nex-font: using %s" family)))
  (nex-log 5 "nex-font: terminal Emacs, font is terminal's job"))

(provide 'nex-font)
;;; nex-font.el ends here

