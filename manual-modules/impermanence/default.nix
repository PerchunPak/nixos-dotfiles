{
  pkgs,
  config,
  ...
}:
let
  # https://github.com/snowfallorg/lib/issues/188
  inherit (config._module.args) utils;
in
{
  imports = [ ./common.nix ];

  config = {
    boot.initrd.systemd = {
      initrdBin = with pkgs; [
        btrfs-progs
        coreutils
        util-linux
        findutils
      ];

      services.wipe-file-systems = (
        let
          btrfs-volume = "/dev/mapper/root_vg-root";
        in
        {
          # Specify dependencies explicitly
          unitConfig.DefaultDependencies = false;
          serviceConfig = {
            # The script needs to run to completion before this service is done
            Type = "oneshot";
            # also print to TTY
            StandardOutput = "journal+console";
            StandardError = "journal+console";
          };
          # This service is required for boot to succeed
          requiredBy = [ "initrd.target" ];
          # Should complete before any file systems are mounted
          before = [ "sysroot.mount" ];

          # Wait for the disk to appear
          requires = [ "${utils.escapeSystemdPath btrfs-volume}.device" ];
          after = [
            "${utils.escapeSystemdPath btrfs-volume}.device"
            # Allow hibernation to resume before trying to alter any data
            "local-fs-pre.target"
          ];

          script = ''
            BTRFS_VOL=${btrfs-volume}
            ${builtins.readFile ./rotate-root.sh}
          '';
        }
      );
    };

    fileSystems."/persist".neededForBoot = true;
  };
}
