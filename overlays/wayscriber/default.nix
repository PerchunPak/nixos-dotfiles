# https://github.com/NixOS/nixpkgs/pull/582779
{ ... }:
final: prev: {
  wayscriber = final.callPackage ./package.nix { };
}
