nix eval --impure --json --expr 'builtins.attrNames (import <nixpkgs> {}).lib.licenses' | jq -r '"meta.license = [", (.[] | "  licenses.\(.)"), "];"'
