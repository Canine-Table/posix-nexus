;;; nex-cfg.el --- nex-cfg.el -*- lexical-binding: t; -*-


(defvar nex-theme-dir (expand-file-name "theme.d" nex-el-root)
	"Directory of nexus theme files.")

(defun nex-theme-load (name)
	"Load theme NAME (a symbol) from `nex-theme-dir'.
Silent no-op if the file is missing."
	(let ((file (expand-file-name (concat (symbol-name name) "-theme.el")
		(when (file-readable-p file)
			(add-to-list 'custom-theme-load-path nex-theme-dir)
			(load-theme name t)
			(nex-log 4 "nex-theme: loaded %s" name))))


(provide 'nex-cfg)
;;; nex-cfg.el ends here

