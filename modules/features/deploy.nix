{
    lib,
    inputs,
    self,
    ...
}:
{
    options.flake = inputs.flake-parts.lib.mkSubmoduleOptions {
        deploy.nodes = lib.mkOption {
            type = lib.types.lazyAttrsOf lib.types.raw;
            default = { };
            description = "deploy-rs nodes";
        };
    };

    config.perSystem = { system, ... }: {
        checks = inputs.deploy-rs.lib.${system}.deployChecks self.deploy;
    };
}
