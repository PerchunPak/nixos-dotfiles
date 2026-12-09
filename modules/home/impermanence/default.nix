{ lib, ... }:
{
  imports = [
    (lib.modules.mkAliasOptionModule [ "my" "persistence" ] [ "home" "persistence" "/persist" ])
  ];

  config = {
    my.persistence = {
      directories = [
        ".cache/huggingface"
        ".cache/nix"
        ".config/Actual"
        ".config/Signal"
        ".config/asciinema"
        ".config/glab-cli"
        ".config/harper-ls"
        ".local/share/Actual"
        ".local/share/DBeaverData"
        ".local/share/Steam"
        ".local/share/docker"
        ".local/share/flatpak"
        ".local/state/wireplumber"
        ".steam"
        "ai"
        "dev"
        "dotfiles"
        "persistent"
      ];
    };
  };
}
