{
  config,
  nixosConfig,
  lib,
  ...
}:
{
  config = lib.mkIf nixosConfig.my.gui.enable {
    services.arrpc.enable = true;

    programs.equibop = {
      enable = true;
      settings = {
        arRPC = true;
        discordBranch = "stable";
        minimizeToTray = false;
        splashColor = "rgb(243, 243, 244)";
        splashBackground = "rgb(44, 45, 50)";
      };
      # nix-instantiate --eval -E 'with (import <nixpkgs> {}).lib; fromJSON (readFile ./settings/settings.json)' | nixfmt - > ~/dotfiles/modules/home/equibop/settings.nix
      equicord.settings = import ./settings.nix;
    };

    home.file = {
      "${config.xdg.configHome}/equibop/settings.json".force = true;
      "${config.xdg.configHome}/equibop/settings/settings.json".force = true;
    };

    my.persistence.directories = [ ".config/equibop" ];
  };
}
