{ ... }: {
    flake.modules.nixos.zoom = {
        programs.zoom-us.enable = true;
    };
}
