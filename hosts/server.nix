{ config, ... }:
let
  settings = config.const;
  inherit (config.flake.modules) homeManager nixos;
  lanInterface = "enp3s0";
  lanNetwork = {
    matchConfig.Name = lanInterface;
    address = [ "${settings.lan.serverAddress}/24" ];
    gateway = [ "192.168.10.1" ];
  };
in
{
  configurations.nixos.server.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = with nixos; [
        adguardhome
        atuin
        authelia
        bazarr
        beszel
        caddy
        calibre
        core
        ddclient
        disko
        excalidraw
        externalDisk
        flaresolverr
        flood
        gitolite
        homepage
        immich
        jellyfin
        kosync
        linkding
        miniflux
        mosh
        networking
        notify
        podman
        podmanServer
        postgresql
        prowlarr
        radarr
        restic
        searxng
        serverLogs
        sftpgo
        shelfmark
        sonarr
        storage
        sunshineProxy
        syncthingServer
      ];

      networking = {
        hostName = "server";
        networkmanager.enable = lib.mkForce false;
        useDHCP = false;
        useNetworkd = true;
      };
      services = {
        resolved.enable = false;
        caddy.virtualHosts = config.caddy.mkVhost {
          name = "kvm";
          port = 80;
          upstream = "${settings.lan.kvmAddress}:80";
        };
      };

      time.hardwareClockInLocalTime = lib.mkForce true;

      security.sudo.wheelNeedsPassword = false;

      externalDisk.device = "/dev/disk/by-label/dock";

      systemd = {
        network = {
          enable = true;
          networks."10-lan" = lanNetwork;
        };

        services.recover-external-disk = {
          description = "Recover the external disk mount";
          serviceConfig = {
            Type = "oneshot";
            Restart = "on-failure";
            RestartSec = "2min";
            RestartSteps = 5;
            RestartMaxDelaySec = "30min";
          };
          script = ''
            if ${pkgs.util-linux}/bin/mountpoint --quiet /mnt/external; then
              exit 0
            fi

            echo "/mnt/external is not mounted. Attempting mnt-external.mount." >&2
            ${pkgs.systemd}/bin/systemctl start mnt-external.mount
          '';
        };

        timers.recover-external-disk = {
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnBootSec = "2m";
            OnUnitActiveSec = "5m";
            Unit = "recover-external-disk.service";
          };
        };
      };

      environment.persistence."/persist".users.${settings.user}.directories = [
        "dotfiles"
      ];

      boot.kernelParams = [
        "usb-storage.quirks=152d:0583:u"
        "usbcore.quirks=152d:0583:k"
      ];

      boot.initrd = {
        availableKernelModules = [ "r8169" ];
        systemd.network = {
          enable = true;
          networks."10-lan" = lanNetwork;
        };
        network.ssh = {
          enable = true;
          port = settings.serverInitrdSshPort;
          hostKeys = [ "/etc/secrets/initrd/ssh_host_ed25519_key" ];
          authorizedKeys = map builtins.readFile [
            ../files/ssh/desktop.txt
            ../files/ssh/laptop.txt
            ../files/ssh/phone.txt
          ];
        };
      };

      disko.mainDiskDevice = "/dev/disk/by-id/ata-Patriot_Burst_7F6E07090B3B00353759";
      hardware.cpu.intel.updateMicrocode = true;

      hardware.graphics = {
        enable = true;
        extraPackages = [ pkgs.intel-media-driver ];
      };

      system.autoUpgrade = {
        enable = true;
        flake = "github:phrmendes/dotfiles#server";
        dates = "06:00,18:00";
        randomizedDelaySec = "5m";
        persistent = true;
      };

      notifyOnFailure = [
        "beszel-hub"
        "caddy"
        "check-external"
        "immich"
        "nixos-upgrade"
        "postgresql"
        "restic-restore-test-databases"
        "restic-restore-test-gitolite"
        "syncthing"
      ];

      systemd.network.links."40-${lanInterface}" = {
        matchConfig.OriginalName = lanInterface;
        linkConfig.WakeOnLan = "magic";
      };

      programs.nushell.enable = false;

      home-manager.users.${settings.user} = {
        programs.nh.flake = "${settings.home}/dotfiles";
        imports = with homeManager; [
          base
          bat
          carapace
          fd
          fzf
          git
          gitolite
          nh
          ripgrep
          shell
          starship
          vivid
          yazi
          zoxide
        ];
      };
    };
}
