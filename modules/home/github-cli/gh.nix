{
  wlib,
  pkgs,
  ...
}:
{
  imports = [ wlib.modules.default ];

  config = {
    package = pkgs.gh;
    runShell = [
      "export GITHUB_TOKEN=\"$(rbw get 'GitHub CLI token')\""
    ];
  };
}
