{ self, ... }: {
    flake.modules.nixos.presets-base = {
        imports = with self.modules.nixos; [
            kernel
            networkManager
            openssh
            agenix

            nixSettings
            locale
            timezone
            allFonts
            iconTheme
            catppuccin
            fish
        ];
    };
}
