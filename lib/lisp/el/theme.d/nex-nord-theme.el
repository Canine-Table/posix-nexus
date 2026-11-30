;;; nex-nord-theme.el --- My Nord theme -*- lexical-binding: t; -*-

(deftheme nex-nord
  "A custom Nord color theme."
  :background-mode 'dark) ; Declare as dark theme

(let ((nord0 "#2E3440")  ; Define Nord palette
      (nord4 "#D8DEE9")
      (nord8 "#88C0D0")
      (nord11 "#BF616A"))
  (custom-theme-set-faces
   'nex-nord
   ;; Set faces here
   `(default ((t (:background ,nord0 :foreground ,nord4))))
   `(font-lock-keyword-face ((t (:foreground ,nord8))))
   `(error ((t (:foreground ,nord11))))))

(provide-theme 'nex-nord)
;;; nex-nord-theme.el ends here
