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

    flake.modules.nixos.presets-desktop = {
        imports = with self.modules.nixos; [
            presets-base

            hyprland

            audio
            bluetooth
            keyd
            opentabletdriver

            sddm
            sddmTheme

            zoom
        ];
    };

    flake.modules.nixos.presets-server = {
        imports = with self.modules.nixos; [
            presets-base

            bootloaderFastTimeout
            limineServerSetup
            opensshDisablePassword
            nixGC

            terminfo
        ];

        boot.tmp.cleanOnBoot = true;
        zramSwap.enable = true;
    };
}
