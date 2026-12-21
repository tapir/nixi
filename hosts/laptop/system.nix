{ home-manager, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/boot.nix
    ../../modules/base.nix
    ../../modules/amd.nix
    ../../modules/kernel-std.nix
    ../../modules/ugreen-dock.nix
    ../../modules/kmscon.nix
    ../../modules/containers.nix
    ../../modules/claude.nix
    ../../modules/openvpn.nix
    ../../modules/zbook-g1a.nix
    ../../modules/fiio.nix
  ];

  system.stateVersion = "26.05";
  home-manager.users.cosku = import ./home.nix;
  networking.hostName = "nixcosh-laptop";

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
    extraSetFlags = [ "--accept-routes=true" ];
  };

  # Laptop specific nix packages
  environment.systemPackages = with pkgs; [
    wireguard-tools
  ];

  # Laptop specific flatpak packages
  services.flatpak = {
    packages = [
      "com.slack.Slack"
      "io.dbeaver.DBeaverCommunity"
    ];
  };
}
