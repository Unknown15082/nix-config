{ self, ... }: {
    flake.modules.nixos.presets-desktop = {
        imports = with self.modules.nixos; [
            presets-base

            hyprland

            audio
            bluetooth
            networkManager
            keyd
            opentabletdriver

            sddm
            sddmTheme

            zoom
        ];
    };
}
