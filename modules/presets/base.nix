{ self, ... }: {
    flake.modules.nixos.presets-base = {
        imports = with self.modules.nixos; [
            kernel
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
