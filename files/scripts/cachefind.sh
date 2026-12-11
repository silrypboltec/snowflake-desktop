#!/usr/bin/env bash

printf "Package: "
read -r package

OUT=$(nix-instantiate '<nixpkgs>' -A "${package}" | xargs nix-store -q)

for cache in \
  "https://cache.nixos.org" \
  "https://nix-gaming.cachix.org" \
  "https://nix-community.cachix.org" \
  "https://ai.cachix.org" \
  "https://cache.xinux.uz" \
  "https://cache.nixos-cuda.org"; do
  if nix path-info --store "$cache" "$OUT" >/dev/null 2>&1; then
    echo "FOUND: $cache"
  else
    echo "miss:  $cache"
  fi
done
