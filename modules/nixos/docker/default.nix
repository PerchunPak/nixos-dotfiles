{ config, pkgs, ... }:
let
  dataRoot = config.virtualisation.docker.daemon.settings.data-root;
  # /run is a tmpfs, so these files only live until the next reboot
  bootMarker = "/run/docker-started-this-boot";
  savedPolicies = "/run/docker-restart-policies";

  # dockerd restarts containers with `always` / `unless-stopped` policies when
  # it starts. Disable those policies on disk before the first start after boot,
  # and restore them once the daemon is up, which does not start the containers.
  disableRestartPolicies = pkgs.writeShellScript "docker-disable-restart-policies" ''
    set -eu
    [ -e ${bootMarker} ] && exit 0
    touch ${bootMarker}
    : > ${savedPolicies}
    for f in ${dataRoot}/containers/*/hostconfig.json; do
      [ -e "$f" ] || continue
      policy=$(${pkgs.jq}/bin/jq -r '.RestartPolicy.Name // "no"' "$f")
      case "$policy" in no | "") continue ;; esac
      retries=$(${pkgs.jq}/bin/jq -r '.RestartPolicy.MaximumRetryCount // 0' "$f")
      [ "$policy" = on-failure ] && [ "$retries" -gt 0 ] && policy="$policy:$retries"
      echo "$(basename "$(dirname "$f")") $policy" >> ${savedPolicies}
      tmp=$(mktemp)
      ${pkgs.jq}/bin/jq -c '.RestartPolicy.Name = "no"' "$f" > "$tmp"
      cat "$tmp" > "$f"
      rm "$tmp"
    done
  '';

  restoreRestartPolicies = pkgs.writeShellScript "docker-restore-restart-policies" ''
    [ -e ${savedPolicies} ] || exit 0
    while read -r id policy; do
      ${config.virtualisation.docker.package}/bin/docker update --restart="$policy" "$id" > /dev/null
    done < ${savedPolicies}
    rm ${savedPolicies}
  '';
in
{
  networking.firewall.trustedInterfaces = [
    "docker0"
    # docker bridges
    "br-+"
  ];

  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
    daemon.settings.data-root = "/persist/system/docker";
    enableOnBoot = false;
  };

  systemd.services.docker.serviceConfig = {
    ExecStartPre = [ disableRestartPolicies ];
    ExecStartPost = [ "-${restoreRestartPolicies}" ];
  };
}
