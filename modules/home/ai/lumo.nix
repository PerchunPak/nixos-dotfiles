{
  wlib,
  pkgs,
  lib,
  ...
}:
{
  imports = [ wlib.modules.default ];

  config = {
    package = pkgs.proton-lumo-code;
    runShell = [
      ''
        if [[ -z "''${LUMO_API_KEY:-}" ]]; then
          LUMO_API_KEY="$(${lib.getExe pkgs.rbw} get 'Lumo API key')" || exit 1
          export LUMO_API_KEY
        fi
      ''
    ];
  };
}
