{
  config,
  nixosConfig,
  ...
}:
{
  home.username = "cosku";
  home.homeDirectory = "/home/${config.home.username}";
  home.stateVersion = nixosConfig.system.stateVersion;

  imports = [
    ../../modules/home/fonts.nix
    ../../modules/home/gtk3.nix
    ../../modules/home/hd599
    ../../modules/home/gnome.nix
    ../../modules/home/mangohud.nix
    ../../modules/home/distrobox.nix
    ../../modules/home/bash.nix
    ../../modules/home/pi
    ../../modules/home/agents
    ../../modules/home/agent-skills.nix
  ];

  programs.bash = {
    shellAliases = {
      nixboot = "cd $HOME/Documents/nixi && sudo nixos-rebuild boot --flake .#desktop --impure --refresh && cd -";
      nixswitch = "cd $HOME/Documents/nixi && sudo nixos-rebuild switch --flake .#desktop --impure --refresh && cd -";
      devreset = "docker pull ghcr.io/tapir/my-arch-dev:latest && yes | distrobox rm arch-dev && distrobox create --no-entry --name arch-dev --image ghcr.io/tapir/my-arch-dev:latest --additional-flags \"--device=nvidia.com/gpu=all\" --volume /run/opengl-driver:/run/opengl-driver --volume /run/opengl-driver-32:/run/opengl-driver-32";
    };
    initExtra = ''
      export VK_DRIVER_FILES=/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json
      export ANDROID_HOME=/opt/android-sdk
      export ANDROID_SDK=/opt/android-sdk
      export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
    '';
  };
}
