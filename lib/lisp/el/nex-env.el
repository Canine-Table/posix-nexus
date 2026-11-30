;;; nex-env.el --- Nexus env resolution -*- lexical-binding: t; -*-

(defun nex-env-user ()
  "Return the current user name, or nil."
  (or (getenv "USER") (getenv "LOGNAME")
      (getenv "USERNAME")     ; Windows
      user-login-name))        ; elisp fallback

(defun nex-env-user-dirs ()
  "Return (RUN . LOG) dirs for the current user under $NEXUS_ENV.
Creates them if missing. Port of the run/log half of nex-cfg.vim."
  (let* ((env  (getenv "NEXUS_ENV"))
         (user (nex-env-user)))
    (when (and env user)
      (let ((run (expand-file-name (concat "run/" user) env))
            (log (expand-file-name (concat "log/" user) env)))
        (nex-fs-mkdirs run log)
        (cons run log)))))
