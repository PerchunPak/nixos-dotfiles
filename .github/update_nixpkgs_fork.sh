#!/usr/bin/env bash
set -ex

system=$(nix-instantiate --eval --raw --expr 'builtins.currentSystem')
nixpkgs_rev=$(
  nix flake metadata --json \
  | jq -er '.locks.nodes."nixpkgs-upstream".locked.rev'
)
nix run ".#pkgs.$system.nixpkgs.ghcherry" -- \
  --target PerchunPak/nixpkgs@patched \
  --first-hard-reset-to "NixOS/nixpkgs/$nixpkgs_rev" \
  `: # proton-lumo-code: init at 0.6.4` \
  https://github.com/NixOS/nixpkgs/pull/600453 \
  `: # t3code: 0.1.17 -> 0.1.18` \
  https://github.com/NixOS/nixpkgs/pull/607480 \
  `: # poetry: relax findpython dependency` \
  https://github.com/NixOS/nixpkgs/pull/607300

nix flake update nixpkgs
