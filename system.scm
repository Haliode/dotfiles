(use-modules (gnu)
             (gnu system privilege)
             (nongnu packages linux)
             (nongnu system linux-initrd)
             (px services networking))

(use-service-modules admin desktop networking xorg)
(use-package-modules admin linux shells xdisorg)

(operating-system
  ;; Kernel
  (kernel linux)
  (initrd microcode-initrd)
  (firmware (list linux-firmware))

  ;; System
  (host-name "vm")
  (keyboard-layout (keyboard-layout "us"))
  (locale "en_US.utf8")
  (timezone "America/Los_Angeles")

  ;; Boot
  (bootloader (bootloader-configuration
                (bootloader grub-efi-bootloader)
                (keyboard-layout keyboard-layout)
                (targets (list "/boot/efi"))))

  ;; Storage
  (mapped-devices (list (mapped-device
                          (source (uuid "8c1981d6-9c91-4b56-978a-d76d7a895871"))
                          (target "cryptroot")
                          (type luks-device-mapping))))
  (file-systems (cons* (file-system
                         (device "/dev/mapper/cryptroot")
                         (mount-point "/")
                         (type "ext4")
                         (dependencies mapped-devices))
                       (file-system
                         (device (uuid "5A03-791A" 'fat32))
                         (mount-point "/boot/efi")
                         (type "vfat"))
                       %base-file-systems))

  ;; Users
  (users (cons* (user-account
                  (name "mango")
                  (comment "Mango")
                  (group "users")
                  (home-directory "/home/mango")
                  (shell (file-append fish "/bin/fish"))
                  (supplementary-groups '("audio" "lp" "netdev" "video" "wheel")))
                %base-user-accounts))

  ;; Packages (no sudo, doas instead)
  (packages (delq sudo %base-packages))
  (privileged-programs
    (delete (file-like->setuid-program (file-append sudo "/bin/sudo"))
            (delete (file-like->setuid-program (file-append sudo "/bin/sudoedit"))
                    %default-privileged-programs)))

  ;; Services
  (services
    (append
      (list
        ;; Session
        (service bluetooth-service-type
                 (bluetooth-configuration
                   (auto-enable? #t)))
        (service elogind-service-type)
        (service gpm-service-type)
        (udev-rules-service 'brightnessctl brightnessctl)
        (service udisks-service-type)

        ;; Networking
        (service mullvad-daemon-service-type)
        (service network-manager-service-type)
        (service ntp-service-type)
        (service tor-service-type)
        (service wpa-supplicant-service-type)

        ;; Security
        (service opendoas-service-type
          (opendoas-configuration
            (rules (list (opendoas-permit-rule
                           (identity ":wheel")
                           (keepenv? #f)
                           (setenv '(("PATH" . #t))))))))
        (service screen-locker-service-type
          (screen-locker-configuration
            (name "hyprlock")
            (program (file-append hyprlock "/bin/hyprlock"))
            (using-pam? #t)
            (using-setuid? #f)))

        ;; Guix
        (simple-service 'nonguix-substitutes guix-service-type
          (guix-extension
            (authorized-keys
              (list (plain-file "non-guix.pub"
                      "(public-key (ecc (curve Ed25519) (q #C1FD53E5D4CE971933EC50C9F307AE2171A2D3B52C804642A7A35F84F3A4EA98#)))")))
            (substitute-urls (list "https://substitutes.nonguix.org")))))

      ;; Auto-login on tty1
      (modify-services %base-services
        (mingetty-service-type config =>
          (if (string=? (mingetty-configuration-tty config) "tty1")
              (mingetty-configuration
                (inherit config)
                (auto-login "mango")
                (shepherd-requirement
                  (cons 'dbus-system
                        (mingetty-configuration-shepherd-requirement config))))
              config))))))
