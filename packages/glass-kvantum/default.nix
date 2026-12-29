# From https://github.com/throughere/.dotfiles
{
  lib,
  runCommand,
  fetchFromGitHub,
  python3,
}:
let
  whitesur = fetchFromGitHub {
    owner = "vinceliuice";
    repo = "WhiteSur-kde";
    rev = "cf4df59ce91004f7ea39358b1b8ff917d5c329f7";
    hash = "sha256-Fi2zffRhTPd07jTe3YgGkgFK4wjPv+Vq0iljWxLQDBU=";
  };
in
runCommand "glass-kvantum"
  {
    meta = {
      description = "Translucent dark Kvantum theme based on WhiteSur";
      homepage = "https://github.com/vinceliuice/WhiteSur-kde";
      license = lib.licenses.gpl3Only;
      platforms = lib.platforms.linux;
    };
  }
  ''
    mkdir -p $out/share/Kvantum/Glass
    ${python3}/bin/python3 ${./generate.py} \
      ${whitesur}/Kvantum/WhiteSur/WhiteSurLiquidDark \
      $out/share/Kvantum/Glass Glass
  ''
