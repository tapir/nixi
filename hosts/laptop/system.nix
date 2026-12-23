{ home-manager, pkgs, ... }:

let
  lanSubnet = "10.88.77.0/24";
  tailscaleSubnet = "100.64.0.0/10";
in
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

  services.openssh = {
    enable = true;
    openFirewall = false;
    listenAddresses = [ { addr = "0.0.0.0"; } ];
    settings = {
      AllowUsers = [
        "cosku@${lanSubnet}"
        "cosku@${tailscaleSubnet}"
      ];
      AuthenticationMethods = "password";
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };
  networking.firewall.extraCommands = ''
    iptables -w -A nixos-fw -i wlp193s0 -s ${lanSubnet} -p tcp --dport 22 -j nixos-fw-accept
    iptables -w -A nixos-fw -i wlp193s0 -s ${lanSubnet} -p udp --dport 60000:61000 -j nixos-fw-accept
  '';

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
    extraSetFlags = [ "--accept-routes=true" ];
  };

  # Laptop specific nix packages
  environment.systemPackages = with pkgs; [
    mosh
  ];

  # Laptop specific flatpak packages
  services.flatpak = {
    packages = [
      "com.slack.Slack"
      "io.dbeaver.DBeaverCommunity"
    ];
  };
}
