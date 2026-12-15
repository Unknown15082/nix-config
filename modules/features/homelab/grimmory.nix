{ inputs, ... }: {
    flake.modules.nixos.grimmory = { config, ... }: {
        age.secrets.grimmory-db-pw = {
            file = inputs.secrets + "/grimmory-db-pw.age";
            mode = "400";
            owner = config.services.grimmory.user;
        };

        services.grimmory = {
            enable = true;

            host = "127.0.0.1";
            port = 6070;
            domain = "books.${config.settings.homelab.domain}";

            booksDir = "/mnt/media/books";

            database = {
                createLocally = true;
                passwordFile = config.age.secrets.grimmory-db-pw.path;
            };
        };

        systemd.services.grimmory = {
            unitConfig.RequiresMountsFor = [ config.services.grimmory.booksDir ];
            serviceConfig.SupplementaryGroups = [ "media" ];
        };

        settings.homelab.vhosts.books = {
            port = config.services.grimmory.port;
            access = "forwardauth";
            bypass = [
                "/api/v1/opds*"
                "/api/koreader*"
            ];
        };
    };
}
