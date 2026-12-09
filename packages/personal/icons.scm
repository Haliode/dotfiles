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


(define-public papirus-icon-theme-recolored
  (package
    (inherit papirus-icon-theme)
    (name "papirus-icon-theme-recolored")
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
                           "-o" "-C" "palebrown"))
                 '("Papirus" "Papirus-Dark"))
                (for-each
                 (lambda (dir)
                   (let ((folder (string-append dir "/folder.svg"))
                         (alias (string-append dir "/inode-directory.svg")))
                     (when (and (file-exists? folder) (file-exists? alias))
                       (delete-file alias)
                       (symlink "folder.svg" alias))))
                 (find-files #$output "^places$" #:directories? #t))))))))))
