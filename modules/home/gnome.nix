{ ... }:

{
  gtk.gtk4.extraCss = ''
    vte-terminal.padded {
      padding-left: 18px;
      padding-right: 18px;
      padding-bottom: 18px;
    }
  '';

  dconf.settings = {
    "org/gnome/mutter" = {
      workspaces-only-on-primary = false;
    };

    "org/gnome/desktop/wm/keybindings" = {
      switch-windows = [ "<Alt>Tab" ];
      switch-windows-backward = [ "<Shift><Alt>Tab" ];
      switch-applications = [ "<Super>Tab" ];
      switch-applications-backward = [ "<Shift><Super>Tab" ];
    };

    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
      ];
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
      name = "Disable Ctrl W";
      command = "true";
      binding = "<Control>w";
    };
  };
}
