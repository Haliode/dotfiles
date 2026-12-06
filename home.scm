(define-module (guix-home-config)
  #:use-module (gnu home)
  #:use-module (gnu home services)
  #:use-module (gnu home services desktop)
  #:use-module (gnu home services shells)
  #:use-module (gnu home services shepherd)
  #:use-module (gnu home services sound)
  #:use-module (gnu packages i2p)
  #:use-module (gnu services)
  #:use-module (gnu system shadow)
  #:use-module (guix gexp))

(define firefox-user-js
  (computed-file "user.js"
    #~(begin
        (use-modules (ice-9 textual-ports))
        (call-with-output-file #$output
          (lambda (out)
            (for-each (lambda (file)
                        (put-string out (call-with-input-file file get-string-all))
                        (newline out))
                      (list #$(local-file "config/firefox/arkenfox.js")
                            #$(local-file "config/firefox/user-overrides.js"))))))))

(define home-config
  (home-environment
    (services
      (append
        (list
          ;; Shells
          (service home-bash-service-type)
          (service home-fish-service-type
            (home-fish-configuration
              (config
                (list (plain-file "aliases"
                                  "alias vi nvim\n")
                      (plain-file "no-greeting"
                                  "set -g fish_greeting\n")
                      (plain-file "start-mango"
                                  "if status is-login; and test (tty) = /dev/tty1\n    exec mango\nend\n")))))

          ;; Session
          (service home-dbus-service-type)
          (service home-pipewire-service-type)
          (simple-service 'i2pd home-shepherd-service-type
            (list (shepherd-service
                    (provision '(i2pd))
                    (documentation "Run the i2pd I2P router.")
                    (start #~(make-forkexec-constructor
                               (list #$(file-append i2pd "/bin/i2pd"))))
                    (stop #~(make-kill-destructor)))))

          ;; Environment
          (simple-service 'my-package-path home-environment-variables-service-type
            '(("GUIX_PACKAGE_PATH" . "$HOME/dotfiles/packages")
              ("QT_PLUGIN_PATH" . "$HOME/.guix-profile/lib/qt6/plugins")
              ("QT_QPA_PLATFORMTHEME" . "kde")))

          ;; ~/.config
          (service home-xdg-configuration-files-service-type
            `(("fastfetch"               ,(local-file "config/fastfetch" #:recursive? #t))
              ("flameshot/flameshot.ini" ,(local-file "config/flameshot/flameshot.ini"))
              ("foot"                    ,(local-file "config/foot" #:recursive? #t))
              ("fuzzel"                  ,(local-file "config/fuzzel" #:recursive? #t))
              ("gdb/gdbinit"             ,%default-gdbinit)
              ("gtk-3.0/settings.ini"    ,(local-file "config/gtk-3.0/settings.ini"))
              ("guix/channels.scm"       ,(local-file "channels.scm"))
              ("hypr"                    ,(local-file "config/hypr" #:recursive? #t))
              ("kdeglobals"              ,(local-file "config/kdeglobals"))
              ("mako/config"             ,(local-file "config/mako/config"))
              ("mango"                   ,(local-file "config/mango" #:recursive? #t))
              ("mangobar"                ,(local-file "config/mangobar" #:recursive? #t))
              ("mozilla/firefox/default/chrome/userChrome.css" ,(local-file "config/firefox/userChrome.css"))
              ("mozilla/firefox/default/user.js" ,firefox-user-js)
              ("mozilla/firefox/profiles.ini"
               ,(plain-file "profiles.ini"
                            "[General]\nStartWithLastProfile=1\nVersion=2\n\n[Profile0]\nName=default\nIsRelative=1\nPath=default\nDefault=1\n"))
              ("nvim"                    ,(local-file "config/nvim" #:recursive? #t))))

          ;; ~/.local/share
          (simple-service 'my-desktop-files home-xdg-data-files-service-type
            `(("applications/foot-server.desktop"
               ,(plain-file "foot-server.desktop"
                            "[Desktop Entry]\nType=Application\nName=Foot Server\nNoDisplay=true\n"))
              ("applications/footclient.desktop"
               ,(plain-file "footclient.desktop"
                            "[Desktop Entry]\nType=Application\nName=Foot Client\nNoDisplay=true\n"))
              ("applications/mullvad-vpn.desktop" ,(local-file "mullvad-vpn.desktop"))))

          ;; ~
          (service home-files-service-type
            `((".Xdefaults" ,%default-xdefaults)
              (".guile"     ,%default-dotguile)
              (".i2pd/tunnels.conf"
               ,(plain-file "tunnels.conf"
                            "[irc-ilita]\ntype = client\naddress = 127.0.0.1\nport = 6668\ndestination = irc.ilita.i2p\n")))))
        %base-home-services))))

home-config
