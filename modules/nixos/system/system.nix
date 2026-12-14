{ config, ... }:
let
  settings = config.const;
in
{
  flake.modules.nixos.system =
    { pkgs, ... }:
    {
      age.identityPaths = [ "/persist${settings.home}/.ssh/age" ];

      environment.systemPackages = [ pkgs.smartmontools ];

      networking = {
        networkmanager.enable = true;
        timeServers = [
          "162.159.200.1" # time.cloudflare.com
          "162.159.200.123" # time.cloudflare.com
          "129.6.15.28" # time-a-g.nist.gov
          "129.6.15.29" # time-b-g.nist.gov
        ];
      };

      security.pki.certificateFiles = [ ../../../files/ca.crt ];
      virtualisation.containers.enable = true;
      services = {
        dbus.packages = with pkgs; [ gcr_4 ];
        udev.enable = true;
        envfs.enable = false;
        fstrim.enable = true;
        ntpd-rs.enable = true;
        smartd = {
          enable = true;
          notifications.wall.enable = true;
        };

        gnome = {
          gcr-ssh-agent.enable = false;
          gnome-keyring.enable = false;
        };

        btrfs.autoScrub = {
          enable = true;
          interval = "monthly";
        };
      };

    };
}
