{ self, ... }: {
    flake.modules.nixos.user-root = { config, pkgs, ... }: {
        imports = [
            self.modules.nixos.userSettings
            self.modules.nixos.homeManagerUser
        ];

        home-manager.users.root.imports = [
            self.modules.homeManager.user-root
        ];
    };

    flake.modules.homeManager.user-root = {
        home.username = "root";
        home.homeDirectory = "/root";

        programs.home-manager.enable = true;
    };
}
