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

      gpus = lib.mkOption {
        type = with lib.types; attrsOf str;
        description = ''
          GPU names mapped to their PCI addresses. Each GPU gets a
          `/dev/dri/<name>` symlink and a display manager session that makes
          it Hyprland's primary GPU, with the rest as secondary.
        '';
        default = { };
        example = {
          dgpu = "0000:03:00.0";
          igpu = "0000:72:00.0";
        };
      };
    };
  };

  config = lib.mkIf config.my.gui.enable {
    # AQ_DRM_DEVICES is split on ":", so by-path names with PCI addresses don't work
    services.udev.extraRules = lib.concatStrings (
      lib.mapAttrsToList (name: address: ''
        SUBSYSTEM=="drm", KERNEL=="card[0-9]*", KERNELS=="${address}", SYMLINK+="dri/${name}"
      '') config.my.hyprland.gpus
    );

    services.displayManager.sessionPackages = lib.mapAttrsToList (
      name: _:
      let
        devices = [ name ] ++ lib.remove name (lib.attrNames config.my.hyprland.gpus);
        launcher = pkgs.writeShellScript "hyprland-${name}" ''
          export AQ_DRM_DEVICES=${lib.concatMapStringsSep ":" (gpu: "/dev/dri/${gpu}") devices}
          exec ${config.programs.hyprland.package}/bin/start-hyprland "$@"
        '';
      in
      pkgs.writeTextFile {
        name = "hyprland-${name}-uwsm";
        destination = "/share/wayland-sessions/hyprland-${name}-uwsm.desktop";
        text = ''
          [Desktop Entry]
          Name=Hyprland (${name})
          Comment=Hyprland with ${name} as the primary GPU, managed by UWSM
          Exec=${lib.getExe config.programs.uwsm.package} start -e -D Hyprland -N "Hyprland (${name})" -- ${launcher}
          DesktopNames=Hyprland
          Type=Application
        '';
        derivationArgs.passthru.providedSessions = [ "hyprland-${name}-uwsm" ];
      }
    ) config.my.hyprland.gpus;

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

    # hypridle lets the suspend continue as soon as hyprlock locks the session.
    # A sleep in its before_sleep_cmd would not delay that, so do it here.
    systemd.services.delay-suspend-after-lock = {
      description = "Delay suspend after locking the screen";
      wantedBy = [ "sleep.target" ];
      before = [ "sleep.target" ];
      serviceConfig.Type = "oneshot";
      script = "sleep 0.5";
    };

    # uwsm hardcodes TimeoutStopSec=10, follow the global default instead
    systemd.user.services."wayland-wm@".serviceConfig.TimeoutStopSec =
      config.systemd.settings.Manager.DefaultTimeoutStopSec;
  };
}
