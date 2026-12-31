#!/usr/bin/env bash

unshell() {
    packages=()
    for package in "$@"; do
        packages+=("github:NixOS/nixpkgs/nixos-unstable#$package")
    done
    nix shell "${packages[@]}"
}
