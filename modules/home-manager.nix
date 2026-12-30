{ inputs, pkgs, ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # Unique suffix, so that an existing backup never blocks the activation.
    backupFileExtension = builtins.readFile (
      pkgs.runCommand "hm-backup-timestamp" { } ''
        TZ="Europe/Berlin" date '+backup-%H:%M:%S@%d.%m.%Y' > $out
      ''
    );
    extraSpecialArgs = { inherit inputs pkgs; };
    sharedModules = import ./home/inputs.nix inputs;
    users = {
      puppy = import ./home;
      root = import ./home/root.nix;
    };
  };
}
