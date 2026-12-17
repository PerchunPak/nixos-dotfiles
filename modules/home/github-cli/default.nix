{ inputs, pkgs, ... }:
let
  wrapper = inputs.wrappers.lib.evalModule ./gh.nix;
in
{
  programs.gh = {
    enable = true;
    package = wrapper.config.wrap { inherit pkgs; };
    settings = {
      git_protocol = "ssh";
    };
  };

  my.persistence.directories = [ ".config/gh" ];
}
