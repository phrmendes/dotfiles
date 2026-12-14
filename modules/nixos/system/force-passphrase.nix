{
  flake.modules.nixos.forcePassphrase =
    {
      config,
      pkgs,
      ...
    }:
    let
      stamp = "luks-passphrase-stamp";
      hours = 48;
      name = "crypted";
      unit = "systemd-cryptsetup@${name}";
      cryptsetup = "${config.boot.initrd.systemd.package}/bin/systemd-cryptsetup";
      unlock = pkgs.writeShellScript "force-passphrase" (
        builtins.readFile ../../../files/scripts/force-passphrase.sh
      );
    in
    {
      boot.initrd = {
        availableKernelModules = [
          "vfat"
          "nls_cp437"
          "nls_iso8859-1"
        ];

        luks.devices.${name}.crypttabExtraOpts = [ ];

        systemd = {
          storePaths = [ unlock ];
          extraBin.cryptsetup = "${pkgs.cryptsetup}/bin/cryptsetup";
          extraBin.timeout = "${pkgs.coreutils}/bin/timeout";
          services.${unit} = {
            overrideStrategy = "asDropin";
            wants = [ "systemd-ask-password-console.path" ];
            after = [ "systemd-ask-password-console.path" ];
            serviceConfig.ExecStart = [
              ""
              unlock
            ];
            environment = {
              NAME = name;
              CRYPTSETUP = cryptsetup;
              ESP = config.fileSystems."/boot".device;
              STAMP = stamp;
              INTERVAL = toString (hours * 3600);
              TPM_TIMEOUT = "90";
            };
          };
        };
      };

      systemd.services.record-passphrase-boot = {
        description = "Record the time of a boot that asked for the passphrase";
        wantedBy = [ "multi-user.target" ];
        requires = [ "boot.mount" ];
        after = [ "boot.mount" ];
        unitConfig.ConditionPathExists = "/run/passphrase-forced";
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = "date +%s > /boot/${stamp} && sync";
      };
    };
}
