(define icon-theme
  (if (equal? (getenv "DOTFILES_THEME") "blue")
      "papirus-icon-theme-ivory"
      "papirus-icon-theme-recolored"))

(specifications->manifest
 (list
  ;; apps
  "dolphin"
  "firefox"
  "icedove-wayland"
  "keepassxc"
  "mpv"
  "obsidian-sandboxed"
  "qbittorrent-sandboxed"
  "torbrowser-sandboxed"
  "zathura"
  "zathura-pdf-mupdf"

  ;; fonts
  "font-geist"
  "font-google-noto"
  "font-google-noto-emoji"
  "font-google-noto-sans-cjk"
  "font-symbols-nerd"

  ;; gaming
  "steam"
  "wine64"

  ;; mango / desktop
  "bibata-cursor-theme"
  "brightnessctl"
  "breeze"
  "cliphist"  
  "foot"
  "flameshot"  
  "fuzzel"
  "grim"
  "hicolor-icon-theme"
  "hyprlock"
  "mako"
  "mangobar"
  "mangowm"
  icon-theme
  "plasma-integration"
  "qtsvg"
  "swaybg"
  "xdg-desktop-portal"
  "xdg-desktop-portal-wlr"
  "xdg-desktop-portal-gtk"
  "wireplumber"
  "wl-clipboard"

  ;; shell / terminal tools
  "btop"
  "fastfetch"
  "fish"
  "git"
  "neovim"
  "openssh"
  ))
