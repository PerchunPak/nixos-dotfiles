{ pkgs, ... }:
{
  home.packages = [ pkgs.process-compose ];

  xdg.configFile."process-compose/settings.yaml".text =
    # yaml
    ''
      theme: Catppuccin Mocha
    '';
}
