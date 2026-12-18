{ inputs, pkgs, ... }:
let
  wrapper = inputs.wrappers.lib.evalModule ./lazygit.nix;
in
{
  programs.lazygit = {
    enable = true;
    package = wrapper.config.wrap { inherit pkgs; };
    settings = {
      customCommands = [
        {
          key = "F";
          command = "git fetch --prune --all";
          context = "files";
          output = "log";
        }
      ];
      gui.filterMode = "fuzzy";
      git = {
        diffRenderers = [
          {
            colorArg = "always";
            command = "delta --dark --paging=never";
          }
        ];
        overrideGpg = true;
        mainBranches = [
          "master"
          "main"
          "develop"
          "dev"
        ];
      };
    };
  };
  my.persistence.files = [ ".config/lazygit/state.yml" ];
}
