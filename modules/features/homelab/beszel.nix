{ inputs, ... }: {
    flake.modules.nixos.beszel = { config, ... }: {
        age.secrets.beszel-key = {
            file = inputs.secrets + "/beszel-key.age";
            mode = "400";
            owner = config.systemd.services.beszel-agent.serviceConfig.User;
        };

        services.beszel = {
            agent = {
                enable = true;
                environment = {
                    LISTEN = "127.0.0.1:45876";
                    KEY_FILE = config.age.secrets.beszel-key.path;
                };
            };

            hub = {
                enable = true;
                host = "127.0.0.1";
                port = 45875;

                environment = {
                    APP_URL = "https://monitor.${config.settings.homelab.domain}";
                    OAUTH_DISABLE_POPUP = "true";
                    TRUSTED_PROXY_IPS = "127.0.0.1,::1";
                    DISABLE_PASSWORD_AUTH = "true";
                };
            };
        };

        systemd.services.beszel-agent.serviceConfig.SupplementaryGroups = [ "podman" ];

        settings.homelab.vhosts.monitor = {
            port = config.services.beszel.hub.port;
            access = "forwardauth";
        };
    };
}
