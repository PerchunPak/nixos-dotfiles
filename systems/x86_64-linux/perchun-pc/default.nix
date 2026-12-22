{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    (import ./disko.nix { device = "/dev/nvme0n1"; })
    ../../../manual-modules/impermanence
    ../../../manual-modules/dns.nix
    ./coolercontrol
    ./openrgb
  ];

  networking.hostName = "perchun-pc";
  networking.interfaces.enp9s0.wakeOnLan.enable = true;

  boot.kernelModules = [ "nct6775" ];

  # Eternico webcam
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="video4linux", ATTR{index}=="0", ATTRS{idVendor}=="32e6", ATTRS{idProduct}=="d412", \
      RUN+="${pkgs.v4l-utils}/bin/v4l2-ctl -d $devnode -c white_balance_automatic=0 -c auto_exposure=1 -c white_balance_temperature=2800 -c brightness=10 -c contrast=32 -c saturation=30 -c hue=-20 -c gamma=131 -c sharpness=15 -c exposure_time_absolute=1000"
  '';
  # The webcam returns to automatic white balance after suspend, so rerun the rule above
  powerManagement.resumeCommands = ''
    udevadm trigger --action=add --subsystem-match=video4linux || true
  '';

  my = {
    user.password = "$y$j9T$d9jmKHxBK8BbsxiDQ94GV/$7x8GrN32KPK7cX9zWPaOwjDfqb58d7cvjDw3/f/Fg81";
    gui.enable = true;
    hyprland.monitors = [
      {
        output = "DP-2";
        mode = "2560x1440@180.00Hz";
        position = "0x0";
        scale = 1;
      }
      {
        output = "HDMI-A-3";
        mode = "1920x1080@60.00Hz";
        position = "2560x0";
        scale = 1;
      }
    ];
    hyprland.gpus = {
      dgpu = "0000:03:00.0";
      igpu = "0000:72:00.0";
    };
    btrfs-snapshots.enable = true;
    wifi.disableOnBoot = true;
    tailscale.personal.enable = true;
    amdgpu.enable = true;
    # flatpak.enable = true;
  };

  virtualisation.docker.storageDriver = "btrfs";
}
