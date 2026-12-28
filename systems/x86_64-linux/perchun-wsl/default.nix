{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    inputs.nixos-wsl.nixosModules.default
    ../../../manual-modules/impermanence-wsl
  ];

  networking.hostName = "perchun-wsl";
  networking.networkmanager.enable = lib.mkForce false;

  my = {
    gui.enable = false;
    user.password = "$y$j9T$MOnKRLa06LS3z.zByavxg0$rqF5HHow3ZgcPJniHR7uu4aC64Kqtke4vE/SZiWVuv7";
    btrfs-snapshots.enable = true;
    tailscale.personal.enable = true;
  };

  wsl = {
    enable = true;
    defaultUser = "perchun";
    interop.includePath = false;

    extraBin = [
      {
        src = "/init";
        name = "wslinfo";
      }
      {
        src = "/init";
        name = "mount.drvfs";
      }
    ];
  };

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "xdg-open" ''
      exec /mnt/c/Windows/System32/rundll32.exe url.dll,FileProtocolHandler "$1"
    '')
  ];
}
