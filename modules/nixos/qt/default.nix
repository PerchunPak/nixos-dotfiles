{
  config,
  lib,
  pkgs,
  ...
}:
let
  ini = pkgs.formats.ini { };

  accent = "203,166,247";
  selection = "136,92,196";

  # From https://github.com/throughere/.dotfiles
  colorScheme = ini.generate "Glass.colors" (
    {
      General = {
        ColorScheme = "Glass";
        Name = "Glass";
      };
    }
    //
      lib.mapAttrs'
        (
          group: background:
          lib.nameValuePair "Colors:${group}" (
            {
              BackgroundNormal = background;
              BackgroundActive = "72,54,104";
              BackgroundNegative = "92,44,58";
              BackgroundNeutral = "84,72,40";
              BackgroundPositive = "46,78,54";
              BackgroundAlternate = "42,42,48";
              DecorationFocus = accent;
              DecorationHover = accent;
              ForegroundActive = accent;
              ForegroundInactive = "162,162,172";
              ForegroundLink = accent;
              ForegroundNegative = "243,139,168";
              ForegroundNeutral = "249,226,175";
              ForegroundNormal = "242,242,245";
              ForegroundPositive = "166,227,161";
              ForegroundVisited = "180,190,254";
            }
            // lib.optionalAttrs (group == "Selection") {
              BackgroundAlternate = selection;
              ForegroundActive = "255,255,255";
              ForegroundInactive = "226,214,250";
              ForegroundNormal = "255,255,255";
            }
          )
        )
        {
          Button = "74,74,82";
          Complementary = "27,27,31";
          Header = "27,27,31";
          Selection = selection;
          Tooltip = "38,38,44";
          View = "34,34,39";
          Window = "27,27,31";
        }
  );
in
{
  qt = {
    enable = config.my.gui.enable;
    platformTheme = "qt5ct";
  };

  # Apps built on KDE libraries take colors from a color scheme, not from the Qt
  # style. By default it is a light one, which is unreadable on the dark glass.
  environment = lib.mkIf config.my.gui.enable {
    etc."xdg/kdeglobals".source = ini.generate "kdeglobals" {
      General = {
        TerminalApplication = "zellij terminal";
        TerminalService = "dev.zellij.Zellij.desktop";
      };
      UiSettings.ColorScheme = "Glass";
    };
    pathsToLink = [ "/share/color-schemes" ];
    systemPackages = [
      (pkgs.runCommandLocal "glass-color-scheme" { } ''
        install -Dm644 ${colorScheme} $out/share/color-schemes/Glass.colors
      '')
    ];
  };
}
