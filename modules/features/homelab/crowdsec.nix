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
                acquisitions = [
                    {
                        source = "journalctl";
                        journalctl_filter = [ "_SYSTEMD_UNIT=sshd.service" ];
                        labels.type = "syslog";
                    }
                ];

                config.api =
                    let
                        datadir = config.services.crowdsec.settings.config.config_paths.data_dir;
                    in
                    {
                        server = {
                            enable = true;
                            listen_uri = "127.0.0.1:7001";
                        };

                        client.credentials_path = "${datadir}/local_api_credentials.yaml";
                        server.online_client.credentials_path = "${datadir}/online_api_credentials.yaml";
                    };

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
