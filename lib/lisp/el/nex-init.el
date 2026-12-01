;;; nex-init.el --- Nexus elisp entry point -*- lexical-binding: t; -*-
;;; Commentary:
;; Assumes NEXUS_LIB and friends are already set by the shell bundle;
;; does not resolve roots, does not read ~/.nx/.nx-root, does not
;; invoke nex-bundle.sh. If NEXUS_LIB is unset, this file was loaded
;; without the toolkit being sourced in the launching shell - signal.
;;
;; Primary target: Emacs 27.2. Older Emacs: capability-gated loads
;; below, with commented stubs marking where backports would go.
;;
;; Re-entrant: safe to load more than once (defvar, add-to-list).
;;; Code:


(defvar nex--initializing-p nil
	"Non-nil while `nex-init.el' is actively executing.")

(unless nex--initializing-p
	(let ((nex--initializing-p t))
		""))

(defvar nex-debug
	(max 0 (min 5 (string-to-number (or (getenv "G_NEX_DEBUG") "1"))))
	"Verbosity from $G_NEX_DEBUG, clamped 0..5.
0 silent; 1 errors; 2 +warnings; 3 +alerts; 4 +info; 5 +debug.")

(defun nex-log-error-p	 () (>= nex-debug 1))
(defun nex-log-warning-p () (>= nex-debug 2))
(defun nex-log-alert-p	 () (>= nex-debug 3))
(defun nex-log-info-p		 () (>= nex-debug 4))
(defun nex-log-debug-p	 () (>= nex-debug 5))

(defun nex-log (level fmt &rest args)
	"Emit a debug message at LEVEL (1..5) if verbosity allows.
FMT and ARGS are passed to `message'; the caller includes any
module prefix (e.g. \"nex-mail: \")."
	(when (>= nex-debug level)
		(apply #'message fmt args)))

(let ((raw-lib (getenv "NEXUS_LIB")))
	(unless (and (stringp raw-lib)
							 (not (string-empty-p raw-lib))
							 (file-directory-p raw-lib))
		(nex-log 1 "nex-init: invalid NEXUS_LIB (%S)" raw-lib))
	(setq nex-lib (file-name-as-directory (expand-file-name raw-lib))))

(defvar nex-el-root (file-name-as-directory
	(expand-file-name "lisp/el" nex-lib))
	"Directory of elisp modules.")

(defvar nex-el-theme-root (file-name-as-directory
	(expand-file-name "theme.d" nex-el-root))
	"Directory of nexus theme files.")

(add-to-list 'load-path nex-el-root)
(add-to-list 'custom-theme-load-path nex-el-theme-root)

(defun nex-load (file)
	"Load FILE from `nex-el-root' if readable. Record in `nex-loaded'.
Silent no-op otherwise. Traces at debug level."
	(let ((path (expand-file-name file nex-el-root)))
		(when (file-readable-p path)
			(nex-log 5 "nex: loading %s" (file-name-nondirectory path))
			(load path nil t)
			(push path nex-loaded))))

;; ---------------------------------------------------------------------------
;; Module manifest (top-level: core + symlink-activated)
;; ---------------------------------------------------------------------------

;; After `nex-el-root` is added to `load-path` and `nex-load` is defined:
(defun nex-load-safe (file)
	"Load FILE via `nex-load', logging errors without aborting `nex-init'."
	(condition-case err
			(nex-load file)
		(error
		 (nex-log 1 "nex: failed loading %s (%S)" file err)
		 nil)))

(defvar nex-loaded nil "List of loaded module paths in load order.")
(setq nex-loaded nil)  ; reset before this load's module sequence

;; 1. Load capability probes explicitly before any capability-gated modules.
(nex-load-safe "nex-capability.el")
(when (fboundp 'nex-capability-refresh)
	(condition-case err
			(nex-capability-refresh)
		(error
		 (nex-log 2 "nex: capability refresh failed (%S)" err))))

(defvar nex-modules nil
	"Top-level modules in `nex-el-root'.")

(setq nex-modules
			(let* ((init-path (expand-file-name "nex-init.el" nex-el-root))
						 (cap-path	(expand-file-name "nex-capability.el" nex-el-root))
						 (files			(directory-files nex-el-root t "^nex-[A-Za-z0-9_-]+\\.el\\'")))
				(mapcar #'file-name-nondirectory
								(delete cap-path (delete init-path files)))))

(mapc #'nex-load-safe nex-modules)
(setq nex-loaded (nreverse nex-loaded))

;; ---------------------------------------------------------------------------
;; Capability-gated modules (live in module.d/, not symlinked at top level)
;; ---------------------------------------------------------------------------

;; 3. Load capability-gated modules from `module.d/'.
(when (and (fboundp 'nex-has-p) (nex-has-p 'native-json))
	(nex-load-safe "module.d/nex-json.el"))

(when (and (fboundp 'nex-has-p) (nex-has-p 'threads))
	(nex-load-safe "module.d/nex-threads.el"))

(when (and (fboundp 'nex-has-p) (nex-has-p 'tree-sitter))
	(nex-load-safe "module.d/nex-treesit.el"))

(when (and (fboundp 'nex-has-p) (nex-has-p 'sqlite))
	(nex-load-safe "module.d/nex-sqlite.el"))

(let ((nex-os-init (nex--os-init-file)))
  (when nex-os-init
		(nex-log 1 "os init file %s loaded" nex-os-init)
    (nex-load-safe nex-os-init)))


(nex-log 5 "nex: init enter (initializing=%S loaded-count=%d)"
				 nex--initializing-p (length nex-loaded))

;; bottom of nex-init.el:
(nex-log 4 "nex: loaded %s"
	(mapconcat #'file-name-nondirectory nex-loaded ", "))

(nex-theme-load 'nex-nord)

(provide 'nex-init)
;;; nex-init.el ends here

