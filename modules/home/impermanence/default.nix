{ lib, ... }:
{
  imports = [
    (lib.modules.mkAliasOptionModule [ "my" "persistence" ] [ "home" "persistence" "/persist" ])
  ];

  config = {
    my.persistence = {
      directories = [
        ".cache/cargo-xwin"
        ".cache/huggingface"
        ".cache/nix"
        ".cargo"
        ".config/Actual"
        ".config/Signal"
        ".config/asciinema"
        ".config/glab-cli"
        ".config/harper-ls"
        ".local/share/Actual"
        ".local/share/DBeaverData"
        ".local/share/Steam"
        ".local/share/docker"
        ".local/share/dolphin"
        ".local/share/flatpak"
        ".local/state/wireplumber"
        ".rustup"
        ".steam"
        "ai"
        "dev"
        "dotfiles"
        "persistent"

        {
          directory = ".local/share/keyrings";
          mode = "0700";
        }
      ];

      files = [
        ".config/telelens/encryption-key"
      ];
    };
  };
}
