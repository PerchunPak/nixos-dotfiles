{ pkgs, ... }:
{
  programs.fish = {
    enable = true;

    interactiveShellInit = # fish
      ''
        set fish_greeting # Disable greeting
        fish_vi_key_bindings # Vim mode
        set PATH "./node_modules/.bin:$PATH"

        ${builtins.readFile ./venv.fish}

        set -U __done_exclude '^(v|nvim|testNvim)'
      '';

    shellAliases = {
      ls = "${pkgs.eza}/bin/eza --icons=always";
      la = "ls -la";
      lt = "la --tree";
      rebuildt = "rebuild -- --show-trace --option eval-cache false";
      rebuildu = "pushd ~/dotfiles && git pull && rebuild && popd";
      mount-diskroot = "sudo mkdir /disk-root && sudo mount /dev/root_vg/root /disk-root";
      shell = "nix-shell --run 'fish' -p";
      nixpkgs-review = "GITHUB_TOKEN=(rbw get 'GitHub CLI token') ${pkgs.nixpkgs-review}/bin/nixpkgs-review";
      list-generations = "sudo nix-env --list-generations --profile /nix/var/nix/profiles/system";
      cl = "clear";
      cll = "cd && clear";
      zz = "zellij";
      "яя" = "zellij";
      ssh-pc = "ssh -o 'ProxyCommand=tailscale-personal nc %h %p' perchun@100.107.234.92";
    };

    plugins = [
      {
        name = "done";
        src = pkgs.fishPlugins.done.src;
      }
      {
        name = "tide";
        src = pkgs.fishPlugins.tide.src;
      }
    ];
  };

  my = {
    persistence.directories = [ ".local/share/fish" ];
    setup-stuff.fish-prompt.command = ''
      ${pkgs.fish}/bin/fish -c 'tide configure --auto --style=Lean --prompt_colors="True color" --show_time=No --lean_prompt_height="One line" --prompt_spacing=Compact --icons="Few icons" --transient=No; set -U tide_right_prompt_items (string match -v kubectl $tide_right_prompt_items)'
    '';
  };
}
