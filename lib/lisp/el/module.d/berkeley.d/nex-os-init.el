;;; nex-os-init.el --- Berkeley Unix OS init -*- lexical-binding: t; -*-
;;; Code:

(let ((cfg (or (and (boundp 'system-configuration)
										(stringp system-configuration)
										system-configuration)
							 "")))
	(cond
	 ((string-match-p "openbsd" cfg)
		(when (fboundp 'nex-load-safe)
			(nex-load-safe "module.d/berkeley.d/nex-openbsd.el")))
	 ((string-match-p "freebsd" cfg)
		(when (fboundp 'nex-load-safe)
			(nex-load-safe "module.d/berkeley.d/nex-freebsd.el")))
	 (t
		(when (fboundp 'nex-load-safe)
			(nex-load-safe "module.d/berkeley.d/nex-bsd.el")))))

(provide 'nex-os-init)
;;; nex-os-init.el ends here

