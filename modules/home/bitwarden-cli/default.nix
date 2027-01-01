{ config, pkgs, ... }:
{
  programs.rbw = {
    enable = true;
    settings = {
      base_url = "https://bw.h4folks.com";
      email = "bw@perchun.it";
      pinentry = pkgs.pinentry-rofi;
      lock_timeout = 3 * 60 * 60;
    };
  };

  # Without this unit, `rbw` starts the agent in the cgroup of its caller. T3 Code
  # kills that cgroup when an AI session ends, which locks the vault. `rbw` looks
  # for this exact unit name and starts it on the first use. Do not start it at
  # login, the agent connects to the clipboard only once, before Wayland is up
  systemd.user.services.rbw-agent = {
    Unit.Description = "Agent that keeps the rbw vault unlocked";
    Service = {
      ExecStart = "${config.programs.rbw.package}/bin/rbw-agent --service";
      Restart = "on-failure";
    };
  };

  my.persistence.directories = [
    ".local/share/rbw"
    ".cache/rbw"
  ];
}
