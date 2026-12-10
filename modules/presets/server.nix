{ self, ... }: {
    flake.modules.nixos.presets-server = {
        imports = with self.modules.nixos; [
            presets-base

            limineServerSetup
            opensshDisablePassword
            nixGC
            bbr

            terminfo
        ];

        boot.loader.timeout = self.lib.mkModified 3;
        boot.tmp.cleanOnBoot = true;
        zramSwap.enable = true;
    };
}
