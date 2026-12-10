{ lib, self, inputs, ... }: {
    flake.modules.nixos.scyllaHardware = { config, ... }: {
        imports = [

        ];

        boot.initrd.availableKernelModules = [
            "ahci"
            "xhci_pci"
            "virtio_pci"
            "virtio_scsi"
            "sd_mod"
            "sr_mod"
        ];
        boot.initrd.kernelModules = [ ];
        boot.kernelModules = [ ];
        boot.extraModulePackages = [ ];

        networking.useDHCP = lib.mkForce true;
        nixpkgs.hostPlatform = "x86_64-linux";
    };

    flake.modules.nixos.scylla = {
        imports = with self.modules.nixos; [
            scyllaHardware
            presets-server
            user-root
            limine
        ];

        home-manager.sharedModules = [
            self.modules.homeManager.scylla
        ];

        networking.hostName = "scylla";
        system.stateVersion = "25.05";
    };

    flake.modules.homeManager.scylla = {
        imports = with self.modules.homeManager; [
            baseUser
            neovimSimple
        ];
    };

    flake.nixosConfigurations.scylla = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            self.modules.nixos.scylla
        ];
    };

    flake.deploy.nodes.scylla = {
        hostname = "scylla";
        sshUser = "root";
        profiles.system = {
            user = "root";
            path = inputs.deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.scylla;
        };
    };
}
