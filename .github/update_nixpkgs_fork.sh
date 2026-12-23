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
  `: # proton-lumo-code: init at 0.6.4` \
  https://github.com/NixOS/nixpkgs/pull/600453 \
  `: # t3code: use nixpkgs Chromium for browser previews` \
  https://github.com/NixOS/nixpkgs/pull/582335 \
  `: # t3code: 0.1.8 -> 0.1.17` \
  https://github.com/NixOS/nixpkgs/pull/589125 \
  `: # antigravity-cli: 1.5.29 -> 1.6.2` \
  https://github.com/NixOS/nixpkgs/pull/605426

nix flake update nixpkgs
