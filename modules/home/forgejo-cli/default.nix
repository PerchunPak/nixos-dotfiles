{ pkgs, ... }:
{
  home.packages = [ pkgs.forgejo-cli ];

  my.persistence.directories = [
    ".config/forgejo-cli"
    ".local/share/forgejo-cli"
  ];
}
