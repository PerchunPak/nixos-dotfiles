{ pkgs, ... }:
let
  buildUbuntuInteractive = pkgs.writeShellApplication {
    name = "build-ubuntu-interactive";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.docker
    ];
    text = ''
      tmpdir=$(mktemp -d)
      trap 'rm -rf "$tmpdir"' EXIT
      docker build --pull --no-cache --tag ubuntu-interactive --file "${./ubuntu-interactive.Dockerfile}" "$tmpdir"
    '';
  };
in
{
  home.packages = [
    (pkgs.writeShellScriptBin "ubuntu-interactive" ''
      set -eou pipefail

      if [[ -z "$(docker images -q ubuntu-interactive 2> /dev/null)" ]]; then
        ${buildUbuntuInteractive}/bin/build-ubuntu-interactive
      fi
      docker run --rm -it "$@" ubuntu-interactive
    '')
  ];

  systemd.user.services.build-ubuntu-interactive = {
    Unit.Description = "Rebuild the ubuntu-interactive Docker image";
    Service = {
      Type = "oneshot";
      ExecStart = "${buildUbuntuInteractive}/bin/build-ubuntu-interactive";
    };
  };

  systemd.user.timers.build-ubuntu-interactive = {
    Unit.Description = "Rebuild the ubuntu-interactive Docker image every seven days";
    Timer = {
      OnCalendar = "weekly";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
