{ config, ... }:
{
  flake.modules.homeManager.packages = { pkgs, ... }: {
    imports = [ config.flake.modules.homeManager.sharedPackages ];

    home.packages =
      (with pkgs; [
        file-roller
        transmission_4-gtk
        gcolor3
        gnome-disk-utility
        gpu-screen-recorder-gtk
        handy
        libqalculate
        lima
        loupe
        pavucontrol
        wl-clipboard
        xre
      ])
      ++ (with pkgs.local; [
        diff-persist
        noctalia-settings-diff
        pin
        screenshot
      ]);
  };
}
