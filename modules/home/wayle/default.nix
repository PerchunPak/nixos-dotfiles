{
  config,
  inputs,
  lib,
  nixosConfig,
  pkgs,
  ...
}:
let
  # Icons bundled with Wayle, replaced with their iOS counterparts
  bundledIcons = {
    battery-0 = [ "tb-battery-vertical" ];
    battery-1 = [ "tb-battery-vertical-1" ];
    battery-2 = [ "tb-battery-vertical-2" ];
    battery-3 = [ "tb-battery-vertical-3" ];
    battery-4 = [ "tb-battery-vertical-4" ];
    backward = [ "ld-skip-back" ];
    bell = [ "ld-bell" ];
    bell-dot = [ "ld-bell-dot" ];
    bell-slash = [ "ld-bell-off" ];
    bluetooth = [
      "ld-bluetooth"
      "ld-bluetooth-searching"
    ];
    bluetooth-connected = [ "ld-bluetooth-connected" ];
    bluetooth-slash = [ "ld-bluetooth-off" ];
    calendar = [ "tb-calendar-time" ];
    camera = [
      "ld-camera"
      "tb-device-computer-camera"
    ];
    check = [ "tb-check" ];
    chevron-down = [ "ld-chevron-down" ];
    chevron-left = [
      "ld-chevron-left"
      "ld-arrow-left"
    ];
    chevron-right = [ "ld-chevron-right" ];
    chevron-up = [ "ld-chevron-up" ];
    desktop = [
      "ld-monitor"
      "tb-device-desktop"
    ];
    eye = [ "ld-eye" ];
    eye-slash = [ "ld-eye-off" ];
    forward = [ "ld-skip-forward" ];
    gamepad = [ "ld-gamepad-2" ];
    headphones = [
      "ld-headphones"
      "tb-headphones"
    ];
    headset = [ "tb-headset" ];
    hifi = [
      "ld-speaker"
      "tb-device-speaker"
    ];
    keyboard = [ "ld-keyboard" ];
    laptop = [ "ld-laptop" ];
    lock = [ "ld-lock" ];
    mic = [
      "ld-mic"
      "tb-microphone"
    ];
    mic-slash = [ "ld-mic-off" ];
    mouse = [ "ld-mouse" ];
    music = [
      "ld-disc-3"
      "ld-music"
    ];
    network = [
      "cm-wired"
      "cm-wired-acquiring"
    ];
    network-slash = [ "cm-wired-disconnected" ];
    pause = [ "ld-pause" ];
    phone = [
      "ld-smartphone"
      "tb-device-mobile"
    ];
    play = [ "ld-play" ];
    printer = [ "ld-printer" ];
    refresh = [ "tb-refresh" ];
    repeat = [ "ld-repeat" ];
    repeat-1 = [ "ld-repeat-1" ];
    shuffle = [ "ld-shuffle" ];
    speaker = [ "ld-volume" ];
    speaker-1 = [ "ld-volume-1" ];
    speaker-2 = [ "ld-volume-2" ];
    speaker-slash = [ "ld-volume-x" ];
    sun = [
      "ld-sun"
      "ld-sun-dim"
      "ld-sun-medium"
    ];
    tablet = [ "ld-tablet" ];
    tv = [ "tb-device-tv" ];
    warning = [ "tb-alert-triangle" ];
    watch = [ "ld-watch" ];
    wifi = [
      "tb-wifi"
      "cm-wireless-connected"
      "cm-wireless-signal-excellent"
    ];
    wifi-good = [ "cm-wireless-signal-good" ];
    wifi-ok = [ "cm-wireless-signal-ok" ];
    wifi-slash = [
      "tb-wifi-off"
      "cm-wireless-disabled"
      "cm-wireless-offline"
    ];
    wifi-weak = [
      "cm-wireless-acquiring"
      "cm-wireless-signal-weak"
      "cm-wireless-signal-none"
    ];
    xmark = [ "ld-x" ];
  };

  # On startup, Wayle replaces icons that are not in its own format with
  # converted copies, and Home Manager then refuses to overwrite those copies.
  # Convert them here, so that Wayle leaves the symlinks alone.
  iconSet =
    pkgs.runCommandLocal "wayle-icons"
      {
        nativeBuildInputs = [
          pkgs.wayle
          # The HTTP client in Wayle does not start without certificates
          pkgs.cacert
        ];
      }
      (
        ''
          export HOME=$TMPDIR XDG_DATA_HOME=$TMPDIR/data
          wayle icons import ${./icons}

          mkdir $out
          for icon in ${./icons}/*.svg; do
            name=$(basename "$icon")
            # Wayle adds the "cm-" prefix on import
            cp "$XDG_DATA_HOME/wayle/icons/hicolor/scalable/actions/cm-$name" "$out/$name"
          done
        ''
        + lib.concatStrings (
          lib.mapAttrsToList (
            icon:
            lib.concatMapStrings (name: ''
              cp $out/ios-${icon}-symbolic.svg $out/${name}-symbolic.svg
            '')
          ) bundledIcons
        )
      );

  appSlots = 8;

  # Window class in lower case to icon name
  appIcons = {
    actual = "com.actualbudget.actual";
    arctracker-link = "arctracker-link";
    chromium-browser = "chromium";
    codex-desktop = "codex-desktop";
    "com.gabm.satty" = "satty";
    "com.heroicgameslauncher.hgl" = "com.heroicgameslauncher.hgl";
    "com.obsproject.studio" = "com.obsproject.Studio";
    "com.t3tools.t3code" = "t3code";
    "com.vysp3r.protonplus" = "com.vysp3r.ProtonPlus";
    "com.wayle.settings" = "wayle-settings";
    dbeaver = "dbeaver";
    "dev.zellij.zellij" = "dev.zellij.Zellij";
    epicgameslauncher = "EpicGamesLauncher";
    equibop = "equibop";
    heroic = "com.heroicgameslauncher.hgl";
    libreoffice-calc = "libreoffice-calc";
    libreoffice-impress = "libreoffice-impress";
    libreoffice-writer = "libreoffice-writer";
    mpv = "mpv";
    "org.coolercontrol.coolercontrol" = "org.coolercontrol.CoolerControl";
    "org.gnome.calculator" = "org.gnome.Calculator";
    "org.gnome.loupe" = "org.gnome.Loupe";
    "org.gnome.meld" = "org.gnome.Meld";
    "org.kde.dolphin" = "org.kde.dolphin";
    "org.kde.kate" = "kate";
    "org.kde.kwrite" = "kwrite";
    "org.kde.partitionmanager" = "partitionmanager";
    "org.openrgb.openrgb" = "org.openrgb.OpenRGB";
    "org.pulseaudio.pavucontrol" = "org.pulseaudio.pavucontrol";
    "org.qbittorrent.qbittorrent" = "qbittorrent";
    signal = "signal-desktop";
    steam = "steam";
    steam_app = "steam";
    "tor browser" = "tor-browser";
    variety = "variety";
    virt-manager = "virt-manager";
    ".virt-manager-wrapped" = "virt-manager";
    zen-beta = "zen-browser";
  };

  appStrip = pkgs.writeShellScript "wayle-app-strip" ''
    export PATH=${
      lib.makeBinPath [
        pkgs.hyprland
        pkgs.jq
        pkgs.socat
        pkgs.gnugrep
        pkgs.coreutils
      ]
    }
    exec ${lib.getExe pkgs.bash} ${./app-strip.sh} "$@"
  '';
in
{
  options = {
    my.wayle = {
      addBatteryModule = lib.mkEnableOption "Battery module in Wayle";
    };
  };

  config = {
    services.wayle = {
      enable = nixosConfig.my.gui.enable;

      settings = {
        bar = {
          # style.scss is written for this scale
          scale = 1.2;
          button-variant = "basic";
          button-label-size = 1.05;
          button-icon-size = 1.05;
          background-opacity = 0;
          inset-edge = 0.3;
          inset-ends = 0.5;
          padding = 0;
          padding-ends = 0.1;
          layout = [
            {
              center = [
                {
                  name = "apps";
                  modules = lib.genList (slot: "custom-app-${toString slot}") appSlots;
                }
              ];
              left = [
                "hyprland-workspaces"
                "cava"
                "media"
              ];
              monitor = "*";
              right = [
                {
                  name = "status";
                  modules = [
                    "brightness"
                    "volume"
                    "network"
                    "idle-inhibit"
                    "bluetooth"
                  ]
                  ++ lib.optional config.my.wayle.addBatteryModule "battery";
                }
                "systray"
                "clock"
                "keyboard-input"
                "notifications"
              ];
            }
          ];
        };
        modules = {
          clock = {
            format = "%H:%M:%S";
            dropdown-show-seconds = false;
          };
          hyprland-workspaces = {
            occupied-color = "#ffffff";
            app-icons-dedupe = false;
            app-icons-show = true;
            monitor-specific = false;
            show-special = false;
            urgent-show = false;
            workspace-padding = 0.25;
            app-icon-map = {
              "class:equibop" = "si-discord-symbolic";
            };
          };
          cava = {
            color = "#ffffffcc";
            bars = 10;
            framerate = 25;
            style = "wave";
            direction = "mirror";
            left-click = "dropdown:media";
            noise-reduction = 0.3;
            monstercat = 0.5;
          };
          idle-inhibit = {
            label-show = false;
            icon-inactive = "tb-zzz-symbolic";
            icon-active = "tb-zzz-off-symbolic";
          };
          keyboard-input = {
            icon-show = false;
            layout-alias-map = {
              "English (US)" = "🇺🇸";
              "Czech (QWERTY)" = "🇨🇿";
              "Ukrainian" = "🇺🇦";
              "Russian" = "💩";
            };
          };

          weather.location = "Prague";

          media.label-max-length = 30;

          bluetooth.label-show = false;
          microphone.label-show = false;
          network.label-show = false;

          custom = lib.genList (slot: {
            id = "app-${toString slot}";
            command = ''exec ${lib.getExe' pkgs.coreutils "tail"} -qn1 -F "$XDG_RUNTIME_DIR/app-strip-${toString slot}"'';
            mode = "watch";
            hide-if-empty = true;
            icon-map = appIcons // {
              default = "application-x-executable";
            };
            label-show = false;
            left-click = "${appStrip} focus ${toString slot}";
          }) appSlots;
        };
      };
    };

    # Liquid glass theme from https://github.com/throughere/.dotfiles
    # The glass itself is drawn by hyprliquid, see the Hyprland layer rules.
    # Wayle creates a placeholder index.scss, so it has to be overwritten.
    xdg.configFile = lib.mkIf nixosConfig.my.gui.enable {
      "wayle/styles/index.scss" = {
        source = ./style.scss;
        force = true;
      };
      "wayle/styles/_menus.scss".source = ./menus.scss;
    };

    xdg.dataFile = lib.mkIf nixosConfig.my.gui.enable {
      "wayle/icons/hicolor/scalable/actions" = {
        source = iconSet;
        recursive = true;
      };
      "wayle/icons/hicolor/scalable/actions/tb-zzz-symbolic.svg".source =
        "${inputs.storage}/icons/tb-zzz-symbolic.svg";
      "wayle/icons/hicolor/scalable/actions/tb-zzz-off-symbolic.svg".source =
        "${inputs.storage}/icons/tb-zzz-off-symbolic.svg";
    };

    systemd.user.services.wayle = {
      Service.Type = "notify";
    };

    systemd.user.services.wayle-app-strip = lib.mkIf nixosConfig.my.gui.enable {
      Unit = {
        Description = "Publish windows of the active workspace to the Wayle bar";
        PartOf = [ config.wayland.systemd.target ];
        After = [ config.wayland.systemd.target ];
      };
      Install.WantedBy = [ config.wayland.systemd.target ];
      Service = {
        ExecStart = "${appStrip} publish ${toString appSlots} ${pkgs.writeText "app-icons.json" (builtins.toJSON appIcons)}";
        Restart = "on-failure";
        RestartSec = 3;
      };
    };

    xdg.portal.extraPortals = [ pkgs.wayle ];
    xdg.portal.config.common."org.freedesktop.impl.portal.Notification" = "wayle";
  };
}
