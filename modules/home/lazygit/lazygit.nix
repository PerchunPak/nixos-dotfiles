{
  wlib,
  pkgs,
  lib,
  ...
}:
{
  imports = [ wlib.modules.default ];

  # Lazygit runs `gh auth token` to show PR icons. The wrapped `gh` asks rbw
  # for the token, which opens a password prompt on every parallel call
  config = {
    package = pkgs.lazygit;
    prefixVar = [
      [
        "PATH"
        ":"
        (lib.makeBinPath [ pkgs.gh ])
      ]
    ];
  };
}
