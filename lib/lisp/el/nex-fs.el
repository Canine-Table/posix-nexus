;;; nex-fs.el --- Nexus filesystem primitives -*- lexical-binding: t; -*-

(require 'subr-x nil t)

(defun nex-fs-basename (path)
	"Return the nondirectory part of PATH. Port of NxBaseName."
	(file-name-nondirectory (directory-file-name path)))

(defun nex-fs-mkdirs (&rest dirs)
	"Create each of DIRS and parents, if missing. Port of NxContainer."
	(dolist (dir dirs)
		(when (and dir (not (file-directory-p dir)))
			(make-directory dir t))))

(defun nex-fs-directory-p (dir)
	"Non-nil if DIR is a readable, searchable directory. Port of NxDirectory.
`file-accessible-directory-p' is the elisp equivalent of checking
r+x on a directory."
	(file-accessible-directory-p dir))

(defun nex-os ()
	"Return a Vim-compatible OS symbol, derived from `system-type'."
	(cond ((eq system-type 'darwin) 'macunix)
				((memq system-type '(gnu gnu/linux gnu/kfreebsd))
				 'unix)
				((memq system-type '(windows-nt ms-dos)) 'win32)
				((eq system-type 'cygwin) 'unix)
				(t 'unknown)))

(provide 'nex-fs)
;;; nex-fs.el ends here

