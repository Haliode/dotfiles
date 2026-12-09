(define-module (personal icons)
  #:use-module (gnu packages gnome-xyz)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix utils))

(define papirus-folders-source
  (origin
    (method url-fetch)
    (uri "https://github.com/PapirusDevelopmentTeam/papirus-folders/archive/refs/tags/v1.14.0.tar.gz")
    (file-name "papirus-folders-1.14.0.tar.gz")
    (sha256 (base32 "1lkdbscg9k8pzr8kvj7p322546wlx4l7vvcixy4dk2k38vdj71v5"))))

;; Papirus with its folders switched to COLOR.  TINT is a list of
;; ("#old" "#new") pairs, applied to that color's folder icons afterwards.
(define* (papirus-with-folders name color #:optional (tint '()))
  (package
    (inherit papirus-icon-theme)
    (name name)
    (arguments
     (substitute-keyword-arguments (package-arguments papirus-icon-theme)
       ((#:phases phases #~%standard-phases)
        #~(modify-phases #$phases
            (add-after 'install 'recolor-folders
              (lambda _
                (invoke "tar" "xf" #$papirus-folders-source)
                (for-each
                 (lambda (theme)
                   (invoke "bash" "papirus-folders-1.14.0/papirus-folders"
                           "-t" (string-append #$output "/share/icons/" theme)
                           "-o" "-C" #$color))
                 '("Papirus" "Papirus-Dark"))
                ;; inode-directory.svg is a copy of the default folder, not a
                ;; symlink, so point it at the recolored folder.svg.
                (for-each
                 (lambda (dir)
                   (let ((folder (string-append dir "/folder.svg"))
                         (alias (string-append dir "/inode-directory.svg")))
                     (when (and (file-exists? folder) (file-exists? alias))
                       (delete-file alias)
                       (symlink "folder.svg" alias))))
                 (find-files #$output "^places$" #:directories? #t))
                ;; Exact shades for this color's folder icons.
                (let ((files (find-files
                              #$output
                              (lambda (file stat)
                                (and (eq? 'regular (stat:type stat))
                                     (or (string-prefix? (string-append "folder-" #$color)
                                                         (basename file))
                                         (string-prefix? (string-append "user-" #$color)
                                                         (basename file))))))))
                  (for-each (lambda (pair)
                              (substitute* files
                                (((car pair)) (cadr pair))))
                            '#$tint))))))))))

;; Orange theme.
(define-public papirus-icon-theme-recolored
  (papirus-with-folders "papirus-icon-theme-recolored" "palebrown"))

;; Blue theme: Papirus' white folders, tinted to #fdfaf4.
(define-public papirus-icon-theme-white
  (papirus-with-folders "papirus-icon-theme-ivory" "white"
                        '(("#e4e4e4" "#fdfaf4")
                          ("#cccccc" "#e2dccf"))))
