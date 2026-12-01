;;; nex-capability.el --- Thorough capability probes for Emacs 27.2..31.1 -*- lexical-binding: t; -*-
;;; Commentary:
;; Probes Emacs features, libraries, and runtime predicates explicitly.
;; Assumes nothing until verified; wraps risky predicates in `condition-case'.
;;; Code:

(defun nex-cap--bool (val)
	"Normalize VAL to strict boolean `t' or `nil'."
	(if val t nil))

(defun nex-cap--safe-call (fn-sym)
	"If FN-SYM is fbound, call it safely; return `nil' on error or if unbound."
	(when (fboundp fn-sym)
		(condition-case nil
				(funcall fn-sym)
			(error nil))))

(defun nex-cap-probe-when-let* ()
	"Return `t' if `when-let*' is available."
	(nex-cap--bool (fboundp 'when-let*)))

(defun nex-cap-probe-if-let* ()
	"Return `t' if `if-let*' is available."
	(nex-cap--bool (fboundp 'if-let*)))

(defun nex-cap-probe-threads ()
	"Return `t' if Emacs thread primitives are available."
	(nex-cap--bool (fboundp 'make-thread)))

(defun nex-cap-probe-native-json ()
	"Return `t' if native JSON parsing is available."
	(nex-cap--bool (fboundp 'json-parse-string)))

(defun nex-cap-probe-native-comp ()
	"Return `t' if native compilation is available at runtime."
	(nex-cap--bool (nex-cap--safe-call 'native-comp-available-p)))

(defun nex-cap-probe-tree-sitter ()
	"Return `t' if built-in tree-sitter is available at runtime."
	(nex-cap--bool (nex-cap--safe-call 'treesit-available-p)))

(defun nex-cap-probe-sqlite ()
	"Return `t' if built-in SQLite is available at runtime."
	(nex-cap--bool (nex-cap--safe-call 'sqlite-available-p)))

(defvar nex-capabilities nil
	"Alist mapping capability symbols to `t' or `nil'.")

(defun nex-capability-refresh ()
	"Re-run all capability probes and update `nex-capabilities'."
	(setq nex-capabilities
				`((when-let*	 . ,(nex-cap-probe-when-let*))
					(if-let*		 . ,(nex-cap-probe-if-let*))
					(threads		 . ,(nex-cap-probe-threads))
					(native-json . ,(nex-cap-probe-native-json))
					(native-comp . ,(nex-cap-probe-native-comp))
					(tree-sitter . ,(nex-cap-probe-tree-sitter))
					(sqlite			 . ,(nex-cap-probe-sqlite))))
	nex-capabilities)

(defun nex-has-p (capability)
	"Return `t' if CAPABILITY is probed as available, else `nil'."
	(nex-cap--bool (cdr (assq capability nex-capabilities))))

(defun nex--os-init-file ()
	"Return relative init filename under `nex-el-root' for `system-type', or nil."
	(pcase system-type
		('gnu/linux		"module.d/linux.d/nex-os-init.el")
		('darwin			"module.d/darwin.d/nex-os-init.el")
		('berkeley-unix	"module.d/berkeley.d/nex-os-init.el")
		('windows-nt	"module.d/windows.d/nex-os-init.el")
		(_						nil)))

(nex-capability-refresh)

(provide 'nex-capability)
;;; nex-capability.el ends here

