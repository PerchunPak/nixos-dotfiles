{
  config,
  lib,
  pkgs,
  ...
}:
# WSL always boots the distro from an ext4 VHDX, and btrfs is only available as
# a kernel module. So the ext4 disk keeps /nix and a btrfs image, and the
# /sbin/init on it mounts the image, rotates the `root` subvolume and
# pivot_roots into it before handing over to the NixOS-WSL systemd shim.
let
  image = "/btrfs.img";
  # where the ext4 disk is mounted after pivot_root
  ext4Root = "/.ext4";
  newRoot = "/.newroot";
  topLevel = "/.btrfs-top";
  mountOptions = "noatime,compress=zstd,discard=async";

  shim = "${config.system.build.nativeUtils}/bin/systemd-shim";
  rotateRoot = pkgs.writeShellScript "rotate-root" (builtins.readFile ../impermanence/rotate-root.sh);

  init = pkgs.writeScript "wsl-btrfs-init" ''
    #!${pkgs.bash}/bin/bash
    umask 022
    export PATH=${
      lib.makeBinPath (
        with pkgs;
        [
          btrfs-progs
          coreutils
          findutils
          gawk
          kmod
          util-linux
        ]
      )
    }

    log() { echo "wsl-btrfs-init: $*" >/dev/kmsg; }

    boot_ext4() {
      log "$1, booting the ext4 root instead"
      shift
      umount -R ${newRoot} 2>/dev/null
      [[ -n "''${loop:-}" ]] && losetup -d "$loop" 2>/dev/null
      exec -a "$0" ${shim} "$@"
    }

    [[ -f ${image} ]] || boot_ext4 "${image} does not exist" "$@"
    modprobe btrfs || boot_ext4 "failed to load btrfs module" "$@"
    loop=$(losetup --find --show --direct-io=on ${image}) || boot_ext4 "failed to set up loop device" "$@"
    MOUNTDIR=${topLevel} BTRFS_VOL=$loop ${rotateRoot} >/dev/kmsg 2>&1 || boot_ext4 "failed to rotate root subvolume" "$@"
    mkdir -p ${newRoot}
    mount -t btrfs -o subvol=root,${mountOptions} "$loop" ${newRoot} || boot_ext4 "failed to mount root subvolume" "$@"
    mkdir -p ${newRoot}/persist ${newRoot}/nix ${newRoot}${ext4Root} ${newRoot}/etc
    mount -t btrfs -o subvol=persist,${mountOptions} "$loop" ${newRoot}/persist || boot_ext4 "failed to mount persist subvolume" "$@"
    mount --bind /nix ${newRoot}/nix || boot_ext4 "failed to bind mount /nix" "$@"

    # WSL generates these on the ext4 disk before running /sbin/init
    cp -a /etc/resolv.conf /etc/hosts ${newRoot}/etc/ 2>/dev/null

    # Mounts WSL made before running /sbin/init (/dev, /proc, /mnt/wsl, /init, ...)
    root_id=$(awk '$5 == "/" { id = $1 } END { print id }' /proc/self/mountinfo)
    mapfile -t wsl_mounts < <(awk -v root="$root_id" '$2 == root && $5 != "${newRoot}" { print $5 }' /proc/self/mountinfo)
    for target in "''${wsl_mounts[@]}"; do
      if [[ -d "$target" ]]; then
        mkdir -p "${newRoot}$target"
      else
        mkdir -p "$(dirname "${newRoot}$target")"
        touch "${newRoot}$target"
      fi
    done

    mount --make-rprivate / || boot_ext4 "failed to make / private" "$@"
    cd ${newRoot} || boot_ext4 "failed to enter ${newRoot}" "$@"
    pivot_root . .${ext4Root} || { cd /; boot_ext4 "pivot_root failed" "$@"; }

    # pivot_root also moved the root of WSL's own processes, so from here on
    # there is no way back. Keep going on errors.
    for target in "''${wsl_mounts[@]}"; do
      mount --move "${ext4Root}$target" "$target" || echo "wsl-btrfs-init: failed to move $target" >/dev/kmsg
    done
    exec -a "$0" ${shim} "$@"
  '';

  pathsOf = p: map (d: d.dirPath) p.directories ++ map (f: f.filePath) p.files;
  persist = config.environment.persistence."/persist";
  persistedPaths =
    pathsOf persist
    ++ lib.concatMap pathsOf (lib.attrValues persist.users)
    ++ lib.concatMap (user: pathsOf user.home.persistence."/persist") (
      lib.attrValues config.home-manager.users
    );

  migrate = pkgs.writeShellApplication {
    name = "wsl-btrfs-migrate";
    runtimeInputs = with pkgs; [
      btrfs-progs
      coreutils
      util-linux
    ];
    text = ''
      size=''${1:-512G}

      [[ $EUID == 0 ]] || { echo "Run me as root" >&2; exit 1; }
      if mountpoint -q ${ext4Root}; then
        echo "Already running from btrfs" >&2
        exit 1
      fi
      [[ ! -e ${image} ]] || { echo "${image} already exists" >&2; exit 1; }
      if [[ "$(readlink -f /nix/var/nix/profiles/system)" != ${config.system.build.toplevel} ]]; then
        echo "Run 'nh os boot' (or 'nixos-rebuild boot') for this configuration first" >&2
        exit 1
      fi

      echo "Creating $size sparse image at ${image}..."
      truncate -s "$size" ${image}
      mkfs.btrfs -L nixos-wsl ${image}
      mkdir -p ${topLevel}
      mount -o loop,${mountOptions} ${image} ${topLevel}
      trap 'umount ${topLevel}' EXIT
      btrfs subvolume create ${topLevel}/root ${topLevel}/persist
      mkdir ${topLevel}/old_roots

      for path in ${lib.escapeShellArgs persistedPaths}; do
        if [[ -e "$path" ]]; then
          echo "Copying $path"
          cp -a --parents "$path" ${topLevel}/persist/
        fi
      done

      echo "Pointing /sbin/init at the btrfs init"
      ln -sfn ${init} "$(readlink -f /sbin)/init"

      echo
      echo "These entries in /home will not be persisted (they stay on the ext4 disk at ${ext4Root}):"
      for home in /home/*; do
        for entry in "$home"/* "$home"/.*; do
          [[ -e "$entry" ]] || continue
          case "$(basename "$entry")" in . | ..) continue ;; esac
          [[ -e "${topLevel}/persist$entry" ]] || echo "  $entry"
        done
      done
      echo
      echo "Done. Run 'wsl --shutdown' from Windows and start WSL again."
    '';
  };
in
{
  imports = [ ../impermanence/common.nix ];

  system.build.wslBtrfsMigrate = migrate;

  # WSL starts plan9 (the \\wsl.localhost server) before /sbin/init, so it
  # keeps serving the ext4 disk after pivot_root, where /home is a stale
  # pre-migration copy. Mounts inside ${ext4Root} are visible to it. / is
  # shared, so persistence mounts added under /home later propagate too
  systemd.services.wsl-expose-home = {
    description = "Expose the btrfs /home to Windows (\\\\wsl.localhost)";
    wantedBy = [ "multi-user.target" ];
    after = [ "local-fs.target" ];
    unitConfig.ConditionPathIsMountPoint = ext4Root;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    path = [ pkgs.util-linux ];
    script = ''
      if ! mountpoint -q ${ext4Root}/home; then
        mount --rbind /home ${ext4Root}/home
      fi
    '';
  };

  system.activationScripts.wslBtrfsInit = lib.stringAfter [ "shimSystemd" "etc" ] ''
    ext4=/
    if ${pkgs.util-linux}/bin/mountpoint -q ${ext4Root}; then
      ext4=${ext4Root}
    fi
    # /sbin is an absolute symlink to /bin, which would resolve inside the new root
    sbin=$ext4/sbin
    if [[ -L "$sbin" ]]; then
      sbin=$ext4$(readlink "$sbin")
    fi
    ln -sfn ${init} "$sbin/init"

    # WSL reads wsl.conf from the ext4 disk, where /etc/static is stale
    if [[ "$ext4" != / ]]; then
      rm -f "$ext4/etc/wsl.conf"
      cp "$(readlink -f /etc/wsl.conf)" "$ext4/etc/wsl.conf"
    fi
  '';
}
