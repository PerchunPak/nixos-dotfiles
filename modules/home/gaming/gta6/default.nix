{
  lib,
  config,
  ...
}:
{
  config = lib.mkIf config.my.gaming.enable {
    my.persistence.directories = [
      ".cache/larp"
      ".config/larp"
      ".local/share/larp"
      ".local/share/umu"

      ".local/share/ViceLauncher"
    ];
  };
}
