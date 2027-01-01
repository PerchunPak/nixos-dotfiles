{
  lib,
  pkgs,
  nixosConfig,
  ...
}:
let
  # `--addons` doesn't register preferences of the add-on, and it crashes
  # without them
  enableMcp = pkgs.writeText "enable-mcp.py" ''
    import addon_utils

    if not addon_utils.check("bl_ext.system.mcp")[1]:
        addon_utils.enable("bl_ext.system.mcp", default_set=True, persistent=True)
  '';

  # The MCP add-on refuses to start without online access
  blender = pkgs.symlinkJoin {
    inherit (pkgs.pkgsRocm.blender) name meta;
    paths = [ pkgs.pkgsRocm.blender ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/blender \
        --set BLENDER_SYSTEM_EXTENSIONS ${pkgs.my.blender-mcp}/share/blender-extensions \
        --add-flags "--online-mode --python ${enableMcp}"
    '';
  };

  mcpServer = {
    command = lib.getExe pkgs.my.blender-mcp;
    env.BLENDER_PATH = lib.getExe blender;
  };
in
{
  config = lib.mkIf nixosConfig.my.gui.enable {
    home.packages = [ blender ];

    programs.claude-code.mcpServers.blender = mcpServer;
    programs.codex.settings.mcp_servers.blender = mcpServer;

    my.persistence.directories = [
      ".cache/blender"
      ".config/blender"
    ];
  };
}
