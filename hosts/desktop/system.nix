{ pkgs, home-manager, ... }:

let
  lanSubnet = "10.88.77.0/24";
  tailscaleSubnet = "100.64.0.0/10";
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/boot.nix
    ../../modules/base.nix
    ../../modules/nvidia.nix
    ../../modules/kernel-xanmod.nix
    ../../modules/steam.nix
    ../../modules/scx-bpfland.nix
    ../../modules/embedded.nix
    ../../modules/kmscon.nix
    ../../modules/containers.nix
    ../../modules/keychron-q1.nix
    ../../modules/openvpn.nix
    ../../modules/fiio.nix
    ../../modules/audio-desktop.nix
    ../../modules/ardour.nix
    ../../modules/stm32-dfu.nix
    ../../modules/epomaker-th80v2.nix
  ];

  system.stateVersion = "26.05";
  home-manager.users.cosku = import ./home.nix;
  networking.hostName = "nixcosh-desktop";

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
    iptables -w -A nixos-fw -i eno1 -s ${lanSubnet} -p tcp --dport 22 -j nixos-fw-accept
    iptables -w -A nixos-fw -i eno1 -s ${lanSubnet} -p udp --dport 60000:61000 -j nixos-fw-accept
  '';

  services.tailscale = {
    enable = true;
    # On the router's LAN already: accepting its subnet route would detour LAN traffic through the tunnel.
    extraSetFlags = [ "--accept-routes=false" ];
  };

  environment.systemPackages = with pkgs; [
    mosh
  ];

  # Desktop specific flatpaks
  services.flatpak = {
    packages = [
      "com.discordapp.Discord"
      "org.blender.Blender"
      "org.kicad.KiCad"
      "com.orcaslicer.OrcaSlicer"
    ];
  };
}
