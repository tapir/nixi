{ lib, pkgs, ... }:

{
  # Enable flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Global env vars
  environment.sessionVariables = {
    SHELL = "${pkgs.bash}/bin/bash";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };

  # Locale
  time.timeZone = "Europe/Amsterdam";
  i18n = {
    defaultLocale = "en_GB.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "nl_NL.UTF-8";
      LC_IDENTIFICATION = "nl_NL.UTF-8";
      LC_MEASUREMENT = "nl_NL.UTF-8";
      LC_MONETARY = "nl_NL.UTF-8";
      LC_NAME = "en_GB.UTF-8";
      LC_NUMERIC = "en_GB.UTF-8";
      LC_PAPER = "en_GB.UTF-8";
      LC_TELEPHONE = "nl_NL.UTF-8";
      LC_TIME = "en_GB.UTF-8";
    };
  };

  # User settings
  users.users.cosku = {
    isNormalUser = true;
    description = "cosku";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # Enable GNOME extensions by default
  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/shell" = {
        enabled-extensions = [
          "clipboard-indicator@tudmotu.com"
          "dash-to-panel@jderose9.github.com"
          "appindicatorsupport@rgcjonas.gmail.com"
        ];
      };
    }
  ];

  # Desktop stuff
  services = {
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
    xserver = {
      enable = true;
      xkb.layout = "tr";
      excludePackages = with pkgs; [ xterm ];
    };
  };

  # Global NixOS packages
  environment = {
    gnome.excludePackages = with pkgs; [
      gnome-tour
      epiphany
      totem
      showtime
      geary
      yelp
      gnome-browser-connector
      gnome-calendar
      gnome-connections
      gnome-contacts
      gnome-characters
      seahorse
      gnome-maps
      gnome-music
      gnome-weather
      gnome-software
      gnome-font-viewer
      snapshot
      gnome-console
      simple-scan
      decibels
      gnome-clocks
      loupe
      papers
      gnome-logs
      gnome-calculator
      baobab
      gnome-text-editor
      gnome-system-monitor
    ];

    systemPackages = with pkgs; [
      distrobox
      vscode
      scx.full
      ptyxis
      google-chrome
      firefox
      git
      resources
      iosevka
      nixfmt
      nixd
      p7zip
      exfatprogs
      usbutils
      pciutils
      refine
      gnomeExtensions.clipboard-indicator
      gnomeExtensions.dash-to-panel
      gnomeExtensions.appindicator
    ];
  };

  # ALT Hub's OCI authenticator needs a session bus even during system activation.
  systemd.services.flatpak-managed-install =
    { ... }:
    {
      config.path = [ pkgs.dbus ];
      options.serviceConfig = lib.mkOption {
        apply =
          service: service // { ExecStart = "${pkgs.dbus}/bin/dbus-run-session -- ${service.ExecStart}"; };
      };
    };

  # Global flatpaks
  services.flatpak = {
    enable = true;
    update.onActivation = true;

    remotes = lib.mkOptionDefault [
      {
        name = "luminus";
        location = "https://flatpak.luminusos.org/stable/luminus-stable.flatpakrepo";
      }
      {
        name = "alt-hub-community";
        location = "https://alt-hub.altlinux.team/doc/repos/alt-hub-community.flatpakrepo";
      }
    ];

    packages = [
      "io.github.kolunmi.Bazaar"
      "com.github.tchx84.Flatseal"
      "io.github.celluloid_player.Celluloid"
      "org.gimp.GIMP"
      "org.gnome.Calculator"
      "org.gnome.Firmware"
      "org.gnome.Logs"
      "org.gnome.Loupe"
      "org.gnome.Papers"
      "org.gnome.TextEditor"
      "org.inkscape.Inkscape"
      "org.onlyoffice.desktopeditors"
      "org.telegram.desktop"
      "org.gtk.Gtk3theme.adw-gtk3"
      "org.gtk.Gtk3theme.adw-gtk3-dark"
      "ca.desrt.dconf-editor"
      {
        appId = "io.github.mrcook1e.TelegramAdwaita//sisyphus";
        origin = "alt-hub-community";
      }
      {
        appId = "org.luminusos.ZapTide";
        origin = "luminus";
      }
    ];

    overrides.global = {
      # Flatpak force-sets GTK_IM_MODULE=ibus in every sandbox (it detects
      # ibus-portal on the session bus, so unsetting it on the host does
      # nothing). The ibus gtk4 IM module in GNOME Platform 51 / fdsdk 26.08
      # recurses into itself on set_client_widget -> stack overflow -> every
      # GTK4 app dies instantly with SIGSEGV. Upstream bug, fixed in neither
      # the runtime nor host ibus yet.
      # "wayland" restores what GTK4 picks natively on a GNOME Wayland session
      # (zwp_text_input_v3 via mutter), so input methods keep working.
      # Drop this once the runtime ships a libim-ibus.so that doesn't recurse.
      Environment.GTK_IM_MODULE = "wayland";

      Context.filesystems = [
        "xdg-config/gtk-3.0:ro"
        "xdg-config/gtk-4.0:ro"
        "xdg-run/dconf:ro"
        "/nix/store:ro"
        "/run/current-system/sw/share/X11/fonts:ro"
        "~/.nix-profile/share/fonts:ro"
        "~/.config/dconf:ro"
      ];
    };

    # X11-only wxGTK flatpaks (metadata requests only --socket=x11, so wx
    # forces GDK_BACKEND=x11) die the same way as the ibus module above: the
    # global GTK_IM_MODULE=wayland makes GTK load im-wayland.so with no
    # Wayland display, and it SIGSEGVs in libwayland-client right after
    # startup. The built-in simple IM context keeps them usable (Latin typing).
    overrides."org.onlyoffice.desktopeditors".Environment.GTK_IM_MODULE = "gtk-im-context-simple";
    overrides."com.prusa3d.PrusaSlicer".Environment.GTK_IM_MODULE = "gtk-im-context-simple";
    overrides."org.kicad.KiCad".Environment.GTK_IM_MODULE = "gtk-im-context-simple";
  };

  # Enable the Nautilus extension for terminal access
  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "ptyxis";
  };

  # AppImage
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # NetworkManager
  networking.networkmanager.enable = true;

  # Unfree packages
  nixpkgs.config.allowUnfree = true;

  # Firmware service
  services.fwupd.enable = true;

  # Remove NixOS menu items
  documentation.nixos.enable = false;

  # Audio
  security.rtkit.enable = true;
  services = {
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  # Optimize disk size
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
  nix.settings.auto-optimise-store = true;
}
