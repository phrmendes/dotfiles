{
  flake.modules.homeManager.nushell =
    {
      lib,
      pkgs,
      ...
    }:
    {
      home.sessionPath = [ "$HOME/.local/bin" ];

      xdg.configFile."nushell/autoload/90-external-completions.nu".text = ''
        $env.config.completions.external.completer = {|place|
          let command = ($place.command | first | default "")
          if $command == "nh" {
            null
          } else {
            do $carapace_completer $place
          }
        }
      '';

      programs.nushell = {
        enable = true;
        package = pkgs.local.nushell;
        settings = {
          show_banner = false;
          edit_mode = "vi";
          history.file_format = "sqlite";
        };
        environmentVariables = {
          PROMPT_INDICATOR_VI_INSERT = "";
          _ZO_MAXAGE = "100000";
        };
        shellAliases.bash = lib.getExe pkgs.bashInteractive;
        extraConfig = ''
          $env.PROMPT_INDICATOR_VI_NORMAL = {|| $"(ansi yellow_bold)[N](ansi reset) " }

          $env.config.menus = ($env.config.menus | each {|menu|
            if $menu.name in [completion_menu ide_completion_menu] {
              $menu | upsert marker ""
            } else {
              $menu
            }
          })
        '';
      };
    };
}
