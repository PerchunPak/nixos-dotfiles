{
  pkgs,
  lib,
  config,
  ...
}:
{
  # Workaround for crashing session on auto-login
  # see https://github.com/NixOS/nixpkgs/issues/103746
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  programs.dconf.enable = true;

  services.gnome.at-spi2-core.enable = true;
  services.gnome.gnome-keyring.enable = config.my.gui.enable;
  # Enabled by gnome-keyring by default
  services.gnome.gcr-ssh-agent.enable = false;

  environment.systemPackages =
    with pkgs;
    lib.mkIf config.my.gui.enable [
      gnome-calculator
      loupe # image viewer
    ];
}
