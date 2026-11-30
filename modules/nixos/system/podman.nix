{
  flake.modules.nixos.podman = { pkgs, ... }: {
    virtualisation = {
      containers.containersConf.settings.engine.runtime = "runc";
      podman = {
        enable = true;
        extraPackages = [ pkgs.runc ];
        dockerCompat = true;
        dockerSocket.enable = true;
        defaultNetwork.settings.dns_enabled = true;
      };
    };

    systemd = {
      services."user@".serviceConfig.Delegate = "cpu cpuset io memory pids";
      sockets.podman.wantedBy = [ "sockets.target" ];
    };
  };
}
