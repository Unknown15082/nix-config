{ inputs, ... }: {
    flake.modules.nixos.suwayomi = { config, pkgs, ... }: {
        age.secrets.suwayomi-pw = {
            file = inputs.secrets + "/suwayomi.age";
            mode = "400";
            owner = config.services.suwayomi-server.user;
        };

        services.suwayomi-server = {
            enable = true;

            # TODO: Wait for https://github.com/NixOS/nixpkgs/pull/560397
            package = pkgs.suwayomi-server.overrideAttrs (finalAttrs: _: {
                version = "2.3.2243";
                src = pkgs.fetchurl {
                    url = "https://github.com/Suwayomi/Suwayomi-Server/releases/download/v${finalAttrs.version}/Suwayomi-Server-v${finalAttrs.version}.jar";
                    hash = "sha256-ghFBsy4XDUoC08vf7Vd+2PB70iOD/19BMuu1rkDpjdU=";
                };
            });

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

                extensionStores = [ "https://github.com/keiyoushi/extensions/raw/repo/index.pb" ];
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
