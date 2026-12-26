{
  lib,
  config,
  nixosConfig,
  pkgs,
  ...
}:
let
  cfg = config.my.gaming;
in
{
  options = {
    my.gaming = {
      enable = (lib.my.mkEnableByDefaultOption "Gaming") // {
        default = nixosConfig.my.gui.enable;
      };
      additional-games = lib.mkOption {
        type = with lib.types; listOf package;
        default = [ ];
      };
    };
  };

  config = lib.mkIf cfg.enable {
    my.persistence.directories = [
      ".config/heroic"
      ".local/share/com.epicgames.eglv2"
      ".local/share/Larian Studios"
      "Games"
    ];

    home.packages =
      with pkgs;
      [
        epic-games-launcher
        heroic
        protonplus
        wineWow64Packages.waylandFull
      ]
      ++ cfg.additional-games;
  };
}
