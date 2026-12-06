{
  lib,
  pkgs,
  config,
  ...
}:
{
  options = {
    my.hyprland = {
      monitors = lib.mkOption {
        type =
          with lib.types;
          oneOf [
            (listOf attrs)
            attrs
            null
          ];
        description = ''
          A list of monitors passed down to hyprland
          https://wiki.hyprland.org/Configuring/Monitors/
        '';
        default = null;
      };
    };
  };

  config = lib.mkIf config.my.gui.enable {
    programs = {
      hyprland = {
        enable = true;
        xwayland.enable = true;
        withUWSM = true;
      };
      hyprlock.enable = true;
    };

    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal ];

    services.displayManager.defaultSession = "hyprland-uwsm";

    # uwsm hardcodes TimeoutStopSec=10, follow the global default instead
    systemd.user.services."wayland-wm@".serviceConfig.TimeoutStopSec =
      config.systemd.settings.Manager.DefaultTimeoutStopSec;
  };
}
