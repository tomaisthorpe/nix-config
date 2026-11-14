{
  pkgs,
  blender-nixpkgs,
  isDesktop ? false, # Add the parameter with default value
  ...
}:
let
  blenderPkgs = import blender-nixpkgs {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  home.packages =
    with pkgs;
    (
      [
        # archives
        zip
        xz
        unzip
        p7zip

        ncdu # disk usage
        cloc

        openssl

        # creative
        inkscape
        gimp3

        prusa-slicer

        # pcb stuff
        kicad

        # messaging
        telegram-desktop
        discord
        signal-desktop

        # devtools
        ripgrep

        # notes
        obsidian

        # misc
        flameshot
        pavucontrol
        pulseaudio
        pulsemixer
        spotify

        kdePackages.okular
        vlc

        zoom-us

        # games
        openttd-jgrpp
        ckan

        appimage-run
        geeqie
        inotify-tools

        bind
      ]
      # Desktop-only packages
      ++ pkgs.lib.optionals isDesktop [
        (vcv-rack.overrideAttrs (_: {
          # The upstream makefile does not make plugins depend on libRack.so.
          makeFlags = [ "all" ];
          postBuild = ''make plugins'';
        }))
        freecad

        godot

        (blenderPkgs.blender.override {
          cudaSupport = true;
        })

        cudaPackages.cudatoolkit

        rpi-imager
      ]
    );

  # allow fontconfig to discover fonts and configurations installed through home.packages
  # Install fonts at system-level, not user-level
  fonts.fontconfig.enable = false;
}
