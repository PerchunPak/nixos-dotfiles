{ config, nixosConfig, ... }:
{
  services.arrpc.enable = nixosConfig.my.gui.enable;

  programs.equibop = {
    enable = nixosConfig.my.gui.enable;
    settings = {
      arRPC = true;
      discordBranch = "stable";
      minimizeToTray = false;
    };
    # nix-instantiate --eval -E 'with (import <nixpkgs> {}).lib; fromJSON (readFile ./settings/settings.json)' | nixfmt - > ~/dotfiles/modules/home/equibop/settings.nix
    equicord.settings = import ./settings.nix;
  };

  home.file = {
    "${config.xdg.configHome}/equibop/settings.json".force = true;
    "${config.xdg.configHome}/equibop/settings/settings.json".force = true;
  };

  my.persistence.directories = [ ".config/equibop" ];
}
