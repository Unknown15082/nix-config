{
    lib,
    self,
    inputs,
    ...
}:
{
    flake.modules.nixos.scyllaHardware = { config, ... }: {
        imports = [
            self.modules.nixos.scyllaDisko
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

        networking.useDHCP = true;
        networking.interfaces.enp1s0.ipv6.addresses = [
            {
                address = "2a01:4f8:c014:f17d::1";
                prefixLength = 64;
            }
        ];
        networking.defaultGateway6 = {
            address = "fe80::1";
            interface = "enp1s0";
        };

        nixpkgs.hostPlatform = "x86_64-linux";
    };

    flake.modules.nixos.scylla = {
        imports = with self.modules.nixos; [
            scyllaHardware
            presets-server
            user-root
            limine

            postgres
            caddy
            caddyTestHost
            caddyAuthHost
            pocket-id
            tinyauth
            crowdsec
            silverbullet
            forgejo
        ];

        home-manager.sharedModules = [
            self.modules.homeManager.scylla
        ];

        networking.hostName = "scylla";
        system.stateVersion = "25.05";

        settings.homelab.domain = "huytran.me";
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

    flake.modules.nixos.scyllaDisko = {
        imports = [
            inputs.disko.nixosModules.disko
        ];

        disko.devices = {
            disk.main = {
                type = "disk";
                device = "/dev/sda";
                content = {
                    type = "gpt";
                    partitions = {
                        boot = {
                            size = "1M";
                            type = "EF02";
                            priority = 1;
                        };
                        ESP = {
                            size = "512M";
                            type = "EF00";
                            content = {
                                type = "filesystem";
                                format = "vfat";
                                mountpoint = "/boot";
                            };
                        };
                        root = {
                            size = "100%";
                            content = {
                                type = "filesystem";
                                format = "ext4";
                                mountpoint = "/";
                            };
                        };
                    };
                };
            };
        };
    };

}
