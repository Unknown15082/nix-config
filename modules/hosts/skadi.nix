{ self, inputs, ... }: {
    flake.modules.nixos.skadiHardware = { config, ... }: {
        # TODO: Generate hardware config on machine
    };

    flake.modules.nixos.skadi = {
        imports = with self.modules.nixos; [
            skadiHardware
            presets-desktop
            user-unknown

            presets-games
            games-steam
        ];

        home-manager.sharedModules = [
            self.modules.homeManager.skadi
        ];

        networking.hostName = "skadi";
        system.stateVersion = "26.11"; # TODO: Verify
    };

    flake.modules.homeManager.skadi = {
        imports = with self.modules.homeManager; [
            desktopUser
            nixvim
        ];
    };

    flake.nixosConfigurations.skadi = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            self.modules.nixos.skadi
        ];
    };
}
