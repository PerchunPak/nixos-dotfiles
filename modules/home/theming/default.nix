{ nixosConfig, pkgs, ... }:
{
  home.packages = with pkgs; [
    morewaita-icon-theme
  ];

  catppuccin.kvantum.enable = false;

  qt = {
    enable = nixosConfig.my.gui.enable;
    platformTheme.name = "qtct";
    style.name = "kvantum";
    kvantum = {
      enable = nixosConfig.my.gui.enable;
      themes = [ pkgs.my.glass-kvantum ];
      settings.General.theme = "Glass";
    };

    qt5ctSettings = {
      Appearance.icon_theme = "MoreWaita";
    };
    qt6ctSettings = {
      Appearance.icon_theme = "MoreWaita";
    };
  };

  gtk = {
    enable = nixosConfig.my.gui.enable;
    iconTheme = {
      name = "MoreWaita";
      package = pkgs.morewaita-icon-theme;
    };
  };
}
