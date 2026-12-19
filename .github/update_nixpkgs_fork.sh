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
  `: # variety: 0.9.0-b1 -> 0.9.2` \
  https://github.com/NixOS/nixpkgs/pull/585616 \
  `: # proton-lumo-code: init at 0.6.4 - #600453` \
  https://github.com/NixOS/nixpkgs/pull/600453 \
  `: # t3code: provide browser libraries for runtime` \
  https://github.com/NixOS/nixpkgs/pull/604362

nix flake update nixpkgs
