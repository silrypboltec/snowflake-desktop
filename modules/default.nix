{ inputs, ... }:
let
  localImports = [
    ./system
    ./services
    ./programs
    ./users
    ./home-manager.nix
    ./packages.nix
  ];
in
{
  imports = [
    # Home-Manager
    inputs.home-manager.nixosModules.home-manager

    # Unsorted
    inputs.spicetify-nix.nixosModules.default
    inputs.stylix.nixosModules.stylix
    inputs.jonabron.nixosModules.urbit

    # Nix-Related
    inputs.nix-index-database.nixosModules.nix-index
    inputs.nur.modules.nixos.default
    inputs.nix-gaming.nixosModules.pipewireLowLatency

    # Package Managers
    inputs.nix-snapd.nixosModules.default
    inputs.flatpaks.nixosModules.default

    # AI
    inputs.nixified-ai.nixosModules.comfyui
    inputs.hermes-agent.nixosModules.default

    # Dank-Material-Shell
    inputs.dms.nixosModules.dank-material-shell
    inputs.dms-plugin-registry.nixosModules.default
  ]
  ++ localImports;
}
