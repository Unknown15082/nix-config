{ inputs, ... }: {
    flake.modules.nixos.suwayomi = { config, ... }: {
        age.secrets.suwayomi-pw = {
            file = inputs.secrets + "/suwayomi.age";
            mode = "400";
            owner = config.services.suwayomi-server.user;
        };

        services.suwayomi-server = {
            enable = true;

            settings.server = {
                ip = "127.0.0.1";
                port = 4567;

                basicAuthEnabled = true;
                basicAuthUsername = "unknown";
                basicAuthPasswordFile = config.age.secrets.suwayomi-pw.path;

                downloadAsCbz = true;
                downloadsPath = "/mnt/media/manga";
                autoDownloadNewChapters = true;
                globalUpdateInterval = 8;

                backupInterval = 1;
                backupTTL = 7;

                extensionRepos = [ "https://github.com/keiyoushi/extensions/raw/repo/index.pb" ];
            };
        };

        users.users.suwayomi.extraGroups = [ "media" ];

        systemd.services.suwayomi-server = {
            unitConfig.RequiresMountsFor = [ "/mnt/media" ];
        };

        settings.homelab.vhosts.manga = {
            port = config.services.suwayomi-server.settings.server.port;
            access = "app";
        };
    };
}
