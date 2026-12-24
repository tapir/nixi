{ pkgs, ... }:

let
  # Without these, JUCE 7 and 8 plugin GUIs never repaint (WaitForVBlank is a
  # stub, https://bugs.winehq.org/show_bug.cgi?id=56799) and lose controls once
  # they do (Direct2D layers are unimplemented). DXVK is no alternative: it
  # leaves Direct2D GUIs blank.
  # From https://github.com/Berny23/wine-juce8-plugin-fixes
  wine = pkgs.wineWow64Packages.staging.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      ./wine-juce-vblank.patch
      ./wine-juce-layers.patch
    ];
  });

  # The latest release (5.1.1) has broken plugin GUI input on Wine 9.22 and
  # later. Drop the source overrides once a newer release is in nixpkgs.
  src = pkgs.fetchFromGitHub {
    owner = "robbert-vdh";
    repo = "yabridge";
    rev = "7529c2d67330f7507649e903ce90782b58153a95";
    hash = "sha256-uJ3fLmmp1X4jUmNkYUWpS5jhNxJZLJsFMWXd918XHTY=";
  };
  version = "5.1.1-unstable-2026-11-08";

  # Keep in sync with subprojects/asio.wrap.
  asio = pkgs.fetchFromGitHub {
    owner = "chriskohlhoff";
    repo = "asio";
    tag = "asio-1-34-2";
    hash = "sha256-B9tFXcmBn7n4wEdnfjw5o90fC/cG5+WMdu/K4T6Y+jI=";
  };

  wineWow64Packages = pkgs.wineWow64Packages // {
    yabridge = wine;
  };

  yabridge = (pkgs.yabridge.override { inherit wineWow64Packages; }).overrideAttrs (old: {
    inherit src version;
    postUnpack = old.postUnpack + ''
      rm -r "$sourceRoot/subprojects/asio"
      cp -R --no-preserve=mode,ownership ${asio} "$sourceRoot/subprojects/asio"
    '';
    # Already dropped upstream.
    patches = builtins.filter (
      p: !(pkgs.lib.hasSuffix "libyabridge-drop-32-bit-support.patch" (toString p))
    ) old.patches;
  });

  yabridgectl = (pkgs.yabridgectl.override { inherit yabridge wineWow64Packages; }).overrideAttrs {
    inherit src version;
    # The Cargo workspace moved to the repository root.
    sourceRoot = src.name;
    buildAndTestSubdir = "tools/yabridgectl";
    patchFlags = [ "-p1" ];
    cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
      inherit src;
      name = "yabridgectl-${version}-vendor";
      hash = "sha256-WQ90IAyoUEDRf/N3XQPSSwZ/Lrtne1Tk6otFPKpA7Ik=";
    };
  };

  ardour = pkgs.symlinkJoin {
    name = "ardour-wrapped-${pkgs.ardour.version}";
    paths = [ pkgs.ardour ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/ardour9 \
        --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath pluginLibs}
    '';
  };

  pluginLibs = with pkgs; [
    # Ardour's JACK backend, which is how it reaches PipeWire.
    pipewire.jack
    # What prebuilt Linux plugins in ~/.vst3 expect from the system.
    alsa-lib
    fontconfig
    freetype
    libGL
    libx11
    libxcb
    libxcursor
    libxext
    libxi
    libxinerama
    libxrandr
    libxscrnsaver
    stdenv.cc.cc
  ];
in
{
  environment.systemPackages = [
    ardour
    wine
    yabridge
    yabridgectl
  ];

  # The PipeWire module grants realtime priority to this group only, and
  # yabridge's Wine processes cannot use the rtkit fallback.
  users.users.cosku.extraGroups = [ "pipewire" ];

  # Overrides the group's 4 GiB: Ardour warns about any limit below total RAM.
  security.pam.loginLimits = [
    {
      domain = "cosku";
      item = "memlock";
      type = "-";
      value = "unlimited";
    }
  ];
}
