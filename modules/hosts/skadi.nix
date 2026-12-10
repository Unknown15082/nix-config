{ self, inputs, ... }: {
    flake.modules.nixos.skadiHardware = { config, ... }: {
        imports = [
            self.modules.nixos.limineWindows
        ];

        boot.initrd.availableKernelModules = [
            "nvme"
            "xhci_pci"
            "ahci"
            "usbhid"
            "usb_storage"
            "sd_mod"
        ];
        boot.initrd.kernelModules = [ "amdgpu" ];
        boot.kernelModules = [ "kvm-amd" ];
        boot.extraModulePackages = [ ];

        nixpkgs.hostPlatform = "x86_64-linux";
        hardware.enableRedistributableFirmware = true;
        hardware.cpu.amd.updateMicrocode = config.hardware.enableRedistributableFirmware;

        # settings.systemd-boot.windows = "HD0b";
        settings.limine.windows = "bfd06a3e-735f-43df-8bc2-5e2ff327f37e";

        fileSystems."/" = {
            device = "/dev/disk/by-label/NIXOS";
            fsType = "btrfs";
            options = [
                "subvol=@"
                "compress=zstd"
                "space_cache=v2"
                "ssd"
            ];
        };

        fileSystems."/home" = {
            device = "/dev/disk/by-label/NIXOS";
            fsType = "btrfs";
            options = [
                "subvol=@home"
                "compress=zstd"
                "space_cache=v2"
                "ssd"
            ];
        };

        fileSystems."/nix" = {
            device = "/dev/disk/by-label/NIXOS";
            fsType = "btrfs";
            options = [
                "subvol=@nix"
                "compress=zstd"
                "noatime"
                "space_cache=v2"
                "ssd"
            ];
        };

        fileSystems."/boot" = {
            device = "/dev/disk/by-label/NIXBOOT";
            fsType = "vfat";
            options = [
                "fmask=0022"
                "dmask=0022"
            ];
        };

        swapDevices = [ ];
    };

    flake.modules.nixos.skadi = {
        imports = with self.modules.nixos; [
            skadiHardware
            presets-desktop
            user-unknown

            limine
            presets-games
            games-steam
            protonvpn

            systemdBootConsoleModeKeep
        ];

        home-manager.sharedModules = [
            self.modules.homeManager.skadi
        ];

        networking.hostName = "skadi";
        system.stateVersion = "26.11";
    };

    flake.modules.homeManager.skadi = {
        imports = with self.modules.homeManager; [
            desktopUser
            nixvim
            deployCli

            homeMonitors
            darkWallpaper
        ];
    };

    flake.nixosConfigurations.skadi = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            self.modules.nixos.skadi
        ];
    };
}
