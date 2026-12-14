{ config, ... }:
let
  settings = config.const;
in
{
  flake.modules.homeManager.ssh = {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*".AddKeysToAgent = "no";
        server = {
          HostName = settings.lan.serverAddress;
          User = settings.user;
        };
        desktop = {
          HostName = settings.lan.desktopAddress;
          User = settings.user;
          ProxyJump = "server";
        };
        laptop = {
          HostName = settings.lan.laptopAddress;
          User = settings.user;
          ConnectTimeout = 5;
        };
        kvm = {
          HostName = settings.lan.kvmAddress;
          User = settings.user;
          ConnectTimeout = 5;
        };
        server-unlock = {
          HostName = settings.lan.serverAddress;
          Port = settings.serverInitrdSshPort;
          User = "root";
          HostKeyAlias = "server-initrd";
          RequestTTY = "yes";
          RemoteCommand = "systemd-tty-ask-password-agent --query";
        };
      };
    };
  };
}
