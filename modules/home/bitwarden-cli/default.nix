{ pkgs, ... }:
{
  programs.rbw = {
    enable = true;
    settings = {
      base_url = "https://bw.perchun.it";
      email = "bw@perchun.it";
      pinentry = pkgs.pinentry-rofi;
      lock_timeout = 3 * 60 * 60;
    };
  };

  my.persistence.directories = [
    ".local/share/rbw"
    ".cache/rbw"
  ];
}
