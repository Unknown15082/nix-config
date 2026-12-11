{ self, ... }: {
    flake.modules.nixos.crowdsec = { config, ... }: {
        imports = [
            self.modules.nixos.crowdsecCaddy
        ];

        services.crowdsec = {
            enable = true;
            autoUpdateService = true;
            extraGroups = [ "systemd-journal" ];

            hub.collections = [
                "crowdsecurity/linux"
                "crowdsecurity/base-http-scenarios"
                "crowdsecurity/http-cve"
            ];

            settings = {
                config.api.server = {
                    enable = true;
                    listen_uri = "127.0.0.1:7001";
                };

                acquisitions = [
                    {
                        source = "journalctl";
                        journalctl_filter = [ "_SYSTEMD_UNIT=sshd.service" ];
                        labels.type = "syslog";
                    }
                ];
            };
        };

        services.crowdsec-firewall-bouncer = {
            enable = true;
            settings.mode = if config.networking.nftables.enable then "nftables" else "iptables";
        };
    };

    flake.modules.nixos.crowdsecCaddy = {
        services.crowdsec = {
            extraGroups = [ "caddy" ];
            readOnlyPaths = [ "/var/log/caddy" ];

            hub.collections = [ "crowdsecurity/caddy" ];

            settings.acquisitions = [
                {
                    source = "file";
                    filenames = [ "/var/log/caddy/access.log" ];
                    labels.type = "caddy";
                }
            ];
        };
    };
}
