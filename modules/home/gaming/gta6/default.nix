{
  lib,
  config,
  ...
}:
{
  config = lib.mkIf config.my.gaming.enable {
    my.persistence.directories = [
      ".cache/PengVIn"
      ".config/PengVIn"
      ".local/share/PengVIn"
      ".local/share/umu"
      ".local/state/PengVIn"
    ];
  };
}
