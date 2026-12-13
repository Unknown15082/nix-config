{ ... }: {
    flake.modules.nixos.postgres = { pkgs, ... }: {
        services.postgresql = {
            package = pkgs.postgresql_17;
        };
    };
}
