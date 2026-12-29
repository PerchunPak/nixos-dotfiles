{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Outside of Plasma there is no menu, and KDE apps then find no applications to
  # open files with
  menu = pkgs.writeText "applications.menu" ''
    <!DOCTYPE Menu PUBLIC "-//freedesktop//DTD Menu 1.0//EN" "http://www.freedesktop.org/standards/menu-spec/1.0/menu.dtd">
    <Menu>
      <Name>Applications</Name>
      <DefaultAppDirs/>
      <DefaultDirectoryDirs/>
      <Include><All/></Include>
    </Menu>
  '';
in
{
  config = lib.mkIf config.my.gui.enable {
    environment.systemPackages = with pkgs.kdePackages; [
      dolphin
      # Thumbnails, and protocols such as sftp
      ffmpegthumbs
      kdegraphics-thumbnailers
      kio-extras
    ];

    environment.etc = {
      # The session sets XDG_MENU_PREFIX to "hyprland-"
      "xdg/menus/applications.menu".source = menu;
      "xdg/menus/hyprland-applications.menu".source = menu;

      # Only defaults, changes made in Dolphin still win
      "xdg/dolphinrc".source = (pkgs.formats.ini { }).generate "dolphinrc" {
        General.ShowSelectionToggle = false;
        DetailsMode = {
          IconSize = 32;
          PreviewSize = 32;
          LeftPadding = 8;
          RightPadding = 14;
        };
        PreviewSettings.Plugins = lib.concatStringsSep "," [
          "appimagethumbnail"
          "audiothumbnail"
          "blenderthumbnail"
          "comicbookthumbnail"
          "cursorthumbnail"
          "djvuthumbnail"
          "ebookthumbnail"
          "exrthumbnail"
          "ffmpegthumbs"
          "fontthumbnail"
          "gsthumbnail"
          "imagethumbnail"
          "jpegthumbnail"
          "kraorathumbnail"
          "mobithumbnail"
          "opendocumentthumbnail"
          "rawthumbnail"
          "svgthumbnail"
          "windowsexethumbnail"
          "windowsimagethumbnail"
        ];
      };
    };
  };
}
