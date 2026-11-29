{
  wlib,
  pkgs,
  lib,
  ...
}:
let
  # Tell models which model they are by prefixing every model's base
  # instructions in a catalog generated from the live one. Setting
  # `model_catalog_json` stops codex from refreshing its model cache, so ask
  # the unwrapped binary for the live catalog first.
  catalog = "\${CODEX_HOME:-$HOME/.codex}/model-identity-catalog.json";
  updateCatalog = pkgs.writeShellScript "codex-update-model-catalog" ''
    codex=${lib.getExe pkgs.codex}
    jq=${lib.getExe pkgs.jq}
    catalog="${catalog}"

    tmp=$(mktemp "$catalog.XXXXXX" 2>/dev/null) || exit 0
    if { "$codex" debug models 2>/dev/null || { [ ! -f "$catalog" ] && "$codex" debug models --bundled 2>/dev/null; }; } |
      "$jq" -e '
        if (.models | length) == 0 then error("empty catalog") else . end
        | {models: [.models[] | .model_messages.instructions_template =
            "You are Codex, running as \(.slug).\n\n" + (.model_messages.instructions_template // "")]}
      ' >"$tmp" 2>/dev/null; then
      mv -f "$tmp" "$catalog"
    else
      rm -f "$tmp"
    fi
  '';
in
{
  imports = [ wlib.modules.default ];

  config = {
    package = pkgs.codex;
    runShell = [ "${updateCatalog}" ];
    flags = {
      "--yolo" = true;
      "-c" = {
        data = ''model_catalog_json="${catalog}"'';
        esc-fn = wlib.escapeShellArgWithEnv;
      };
    };
  };
}
