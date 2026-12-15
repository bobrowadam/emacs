;;; stale-eln.el --- List native code older than its Lisp source  -*- lexical-binding: t; -*-

;; Usage: emacs -Q --batch -l stale-eln.el -f bmacs-stale-eln NATIVE-LISP-DIR
;; Prints SOURCE<TAB>ELN for each .eln in NATIVE-LISP-DIR compiled from
;; an earlier version of a file under `lisp-directory'.

;;; Code:

(require 'comp)

(defun bmacs-stale-eln ()
  "Print stale native code in the directory named by the next argument."
  (let ((base (file-name-as-directory
               (expand-file-name (pop command-line-args-left)))))
    (dolist (source (directory-files-recursively lisp-directory "\\.el\\'"))
      (let* ((current (comp-el-to-eln-filename source base))
             ;; NAME-FILEHASH-CONTENTHASH.eln; match other content hashes.
             (prefix (replace-regexp-in-string
                      "[^-]+\\.eln\\'" "" (file-name-nondirectory current)))
             (directory (file-name-directory current)))
        (when (and (not (file-exists-p current)) (file-directory-p directory))
          (dolist (old (directory-files
                        directory t
                        (concat "\\`" (regexp-quote prefix) "[^-]+\\.eln\\'")))
            (princ (format "%s\t%s\n" source old))))))))

;;; stale-eln.el ends here
