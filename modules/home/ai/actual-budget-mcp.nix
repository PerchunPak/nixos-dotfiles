{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.age) secrets;

  server = pkgs.writeShellApplication {
    name = "actual-budget-mcp";
    text = ''
      # Codex doesn't pass this to MCP servers, but agenix paths need it
      export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

      # Despite the name, this also takes an API key
      ACTUAL_SESSION_TOKEN="$(<"${secrets.actual-api-key.path}")"
      ACTUAL_ENCRYPTION_PASSWORD="$(<"${secrets.actual-encryption-password.path}")"
      export ACTUAL_SESSION_TOKEN ACTUAL_ENCRYPTION_PASSWORD

      export ACTUAL_SERVER_URL="https://actual.h4folks.com"
      export ACTUAL_BUDGET_ID="2d49a8b1-1961-436e-bab3-5d10831bfe18"
      export ACTUAL_READ_ONLY=1

      exec ${lib.getExe pkgs.my.actual-budget-mcp} "$@"
    '';
  };
in
{
  age.secrets.actual-api-key.file = lib.my.toSecretFile "actual-api-key";
  age.secrets.actual-encryption-password.file = lib.my.toSecretFile "actual-encryption-password";

  programs.claude-code.mcpServers.actual-budget.command = lib.getExe server;
  programs.codex.settings.mcp_servers.actual-budget.command = lib.getExe server;

  my.persistence.directories = [ ".local/share/actual-budget-mcp" ];
}
