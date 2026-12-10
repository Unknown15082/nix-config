{ self, inputs, ... }: {
    flake.modules.nixos.pocket-id = { config, ... }: {
        age.secrets.pocket-id = {
            file = inputs.secrets + "/pocketid.age";
            owner = config.services.pocket-id.user;
        };

        services.pocket-id = {
            enable = true;
            credentials.ENCRYPTION_KEY = config.age.secrets.pocket-id.path;
            settings = {
                APP_URL = "https://id.${config.settings.homelab.domain}";
                TRUST_PROXY = true;
                HOST = "127.0.0.1";
                PORT = 1411;
            };
        };

        settings.homelab.vhosts.id = {
            port = config.services.pocket-id.settings.PORT;
            access = "public";
        };
    };
}
