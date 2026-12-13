{ inputs, ... }:
let
    stableOverlay = final: prev: {
        stable = import inputs.nixpkgs-stable {
            inherit (final.stdenv.hostPlatform) system;
            inherit (prev) config;
        };
    };
in
{
    flake.modules.nixos.nixpkgsStable = {
        nixpkgs.overlays = [ stableOverlay ];
    };
}
