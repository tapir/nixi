{ pkgs, ... }:

{
  fonts.packages = [ pkgs.iosevka ];

  services.kmscon = {
    enable = true;
    useXkbConfig = true;
    config.font-name = "Iosevka Extended";
  };
}
