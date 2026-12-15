{ lib, pkgs, ... }:
{
  home = {
    username = "perchun";
    homeDirectory = "/home/perchun";
  };

  my = {
  };

  programs.rbw.settings.pinentry = lib.mkForce (
    pkgs.writeShellScriptBin "pinentry-windows" ''
      exec "/mnt/c/Program Files/Gpg4win/bin/pinentry.exe" "$@"
    ''
  );

  # `allowUnfree` for experimental nix commands
  xdg.enable = true;
  xdg.configFile."nixpkgs/config.nix".text = "{ allowUnfree = true; }";

  programs.home-manager.enable = true;

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "23.11";
}
