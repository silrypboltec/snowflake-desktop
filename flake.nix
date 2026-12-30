{
  description = "Snowflake NixOS System Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flatpaks.url = "github:in-a-dil-emma/declarative-flatpak/latest";
    ethereum.url = "github:nix-community/ethereum.nix";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    millennium.url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";
    jonabron.url = "github:librepup/jonabron";
    # Nix-related
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-snapd = {
      url = "github:nix-community/nix-snapd";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-gaming.url = "github:fufexan/nix-gaming";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    nix-alien.url = "github:thiagokokada/nix-alien";
    nix-search-tv.url = "github:3timeslazy/nix-search-tv";
    nix-init.url = "github:nix-community/nix-init";
    # Desktops / shells
    naitre = {
      url = "github:silrypboltec/NaitreHUD?ref=bleeding";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    akuma = {
      url = "github:silrypboltec/AKUTEN";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    draugr.url = "github:silrypboltec/Draugr";
    durios.url = "github:silrypboltec/Durios";
    dms.url = "github:duxlabs-dev/dux-shell";
    dms-plugin-registry = {
      url = "github:duxlabs-dev/dux-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dgop = {
      url = "github:duxlabs-dev/dux-gop";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Editors
    nixmacs = {
      url = "github:librepup/NixMacs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nixvim.url = "github:nix-community/nixvim/nixos-26.05";
    # Browsers
    helium.url = "github:tomsch/helium-nix";
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # AI
    nixified-ai.url = "github:nixified-ai/flake";
    hermes-agent.url = "github:NousResearch/hermes-agent";
  };
  outputs =
    inputs@{ nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
      # Standalone Home-Manager: `home-rebuild` alias.
      mkHome =
        module:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${system};
          extraSpecialArgs = { inherit inputs; };
          modules = import ./modules/home/inputs.nix inputs ++ [ module ];
        };
    in
    {
      # System: modules/ (see NOTES.md). Rebuild: `rebuild` function.
      nixosConfigurations.snowflake = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          ./hardware-configuration.nix
          ./modules
        ];
      };
      homeConfigurations.puppy = mkHome ./modules/home;
      homeConfigurations.root = mkHome ./modules/home/root.nix;
    };
}
