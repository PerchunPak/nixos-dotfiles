{
  wlib,
  pkgs,
  ...
}:
{
  imports = [ wlib.modules.default ];

  config = {
    package = pkgs.claude-code;
    envDefault = {
      DISABLE_NON_ESSENTIAL_MODEL_CALLS = "1";
      DISABLE_TELEMETRY = "1";
      DISABLE_INSTALLATION_CHECKS = "1";
    };
    flags = {
      "--dangerously-skip-permissions" = true;
    };
  };
}
