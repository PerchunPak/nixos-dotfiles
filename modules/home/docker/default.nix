{ pkgs, lib, ... }:
{
  programs.docker-cli = {
    enable = true;
    settings = {
      credHelpers = {
        "registry.git.alteryx.com" = "glab";
        "registry.gitlab.com" = "glab";
      };
    };
  };

  home.packages = [
    (pkgs.writeShellScriptBin "docker-credential-glab" ''
      exec ${lib.getExe pkgs.glab} auth docker-helper "$@"
    '')
  ];
}
