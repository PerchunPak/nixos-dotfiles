{ pkgs, lib, ... }:
{
  # Configure keymap
  services.xserver.xkb = {
    layout = "us,cz,ua,ru";
    variant = ",qwerty,,";
  };

  # Set your time zone.
  time.timeZone = "Europe/Prague";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  boot.loader = {
    grub = {
      enable = lib.mkDefault true;
      device = "nodev";
      efiSupport = true;
      useOSProber = true;
    };
    efi.canTouchEfiVariables = true;
  };

  networking.networkmanager.enable = true;

  security.polkit.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  environment.variables = {
    EDITOR = "nvim";
    SSL_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
  };

  environment.defaultPackages = with pkgs; [
    gcc
  ];

  services.upower.enable = true;

  boot.supportedFilesystems = [
    "btrfs"
    "exfat"
    "ntfs"
    "sshfs"
    "virtiofsd"
    "xfs"
  ];

  nix.package = pkgs.nixVersions.latest;
  # All disk access froze on 7.4.0 on 2026-12-29, the cause is unknown. Go back to
  # linuxPackages_latest once 7.4 has a few stable releases
  boot.kernelPackages = pkgs.linuxPackages_7_3;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "23.11";
}
