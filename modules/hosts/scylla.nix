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
            self.modules.nixos.scyllaMediaStorage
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

        boot.growPartition = true;
        fileSystems."/".autoResize = true;
    };

    flake.modules.nixos.scylla = {
        imports = with self.modules.nixos; [
            scyllaHardware
            presets-server
            user-root
            limine

            databases
            caddy
            pocket-id
            tinyauth
            crowdsec
            silverbullet
            forgejo
            paperless
            beszel
            grimmory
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

    flake.modules.nixos.scyllaMediaStorage = { config, pkgs, ... }: {
        age.secrets.storagebox-media = {
            file = inputs.secrets + "/storagebox-media.age";
        };

        environment.systemPackages = [ pkgs.cifs-utils ];

        fileSystems."/mnt/media" = {
            device = "//u749009-sub1.your-storagebox.de/u749009-sub1";
            fsType = "cifs";
            options = [
                "credentials=${config.age.secrets.storagebox-media.path}"
                "seal"
                "iocharset=utf8"
                "uid=0"
                "gid=${toString config.users.groups.media.gid}"
                "file_mode=0664"
                "dir_mode=0775"
                "x-systemd.automount"
                "noauto"
                "x-systemd.mount-timeout=30"
                "_netdev"
                "nofail"
            ];
        };

        users.groups.media.gid = 2001;
    };
}
