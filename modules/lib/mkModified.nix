{ lib, ... }: {
    flake.lib.mkModified = lib.mkOverride 99;
}
