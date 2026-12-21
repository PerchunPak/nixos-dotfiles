{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.wayscriber;
  tomlFormat = pkgs.formats.toml { };
in
{
  options.services.wayscriber = {
    enable = lib.mkEnableOption "wayscriber, a screen annotation tool for Wayland";

    package = lib.mkPackageOption pkgs "wayscriber" { };

    settings = lib.mkOption {
      inherit (tomlFormat) type;
      default = { };
      example = lib.literalExpression ''
        {
          drawing = {
            default_color = "red";
            default_thickness = 3.0;
          };
          keybindings.exit = [ "Escape" ];
        }
      '';
      description = ''
        Configuration written to {file}`$XDG_CONFIG_HOME/wayscriber/config.toml`.
        See <https://github.com/devmobasa/wayscriber/blob/master/config.example.toml>
        for the available options.

        When this is set, the file is a read-only symlink into the Nix store,
        so saving from `wayscriber-configurator` or editing shortcuts, presets,
        and quick colors from the overlay fails.
      '';
    };

    extraArgs = lib.mkOption {
      type = with lib.types; listOf str;
      default = [ ];
      example = [ "--no-tray" ];
      description = "Extra arguments passed to `wayscriber --daemon`.";
    };

    systemdTargets = lib.mkOption {
      type = with lib.types; listOf str;
      default = [ config.wayland.systemd.target ];
      defaultText = lib.literalExpression "[ config.wayland.systemd.target ]";
      description = "The systemd targets that start the wayscriber daemon.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    xdg.configFile."wayscriber/config.toml" = lib.mkIf (cfg.settings != { }) {
      source = tomlFormat.generate "wayscriber-config.toml" cfg.settings;
    };

    systemd.user.services.wayscriber = {
      Unit = {
        Description = "Wayscriber - Screen annotation tool for Wayland";
        Documentation = "https://wayscriber.com";
        PartOf = cfg.systemdTargets;
        After = cfg.systemdTargets;
        ConditionEnvironment = "WAYLAND_DISPLAY";
        X-Restart-Triggers = lib.mkIf (cfg.settings != { }) [
          config.xdg.configFile."wayscriber/config.toml".source
        ];
      };

      Service = {
        Type = "simple";
        ExecStart = lib.escapeShellArgs (
          [
            (lib.getExe cfg.package)
            "--daemon"
          ]
          ++ cfg.extraArgs
        );
        Restart = "on-failure";
        RestartSec = 5;
        # Exit code 75 means another daemon is already running.
        RestartPreventExitStatus = 75;
        SuccessExitStatus = 75;
        # Screenshots shell out to grim, slurp, and wl-copy, which the
        # package's own unit puts on PATH the same way.
        Environment = [
          "PATH=${
            lib.makeBinPath [
              pkgs.grim
              pkgs.slurp
              pkgs.wl-clipboard
            ]
          }:/run/current-system/sw/bin:/etc/profiles/per-user/%u/bin:%h/.nix-profile/bin"
        ];
      };

      Install.WantedBy = cfg.systemdTargets;
    };
  };
}
