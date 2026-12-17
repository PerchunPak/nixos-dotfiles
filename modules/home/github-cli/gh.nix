{
  wlib,
  pkgs,
  lib,
  ...
}:
{
  imports = [ wlib.modules.default ];

  config = {
    package = pkgs.gh;
    runShell = [
      "export GITHUB_TOKEN=\"$(${lib.getExe pkgs.rbw} get 'GitHub CLI token')\""
    ];
  };
}
