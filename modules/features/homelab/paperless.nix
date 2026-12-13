{ self, inputs, ... }: {
    flake.modules.nixos.paperless = { config, ... }: {
        imports = [
            self.modules.nixos.gotenbergV8
        ];

        age.secrets.paperless = {
            file = inputs.secrets + "/paperless.age";
            mode = "400";
            owner = config.services.paperless.user;
        };

        services.paperless = {
            enable = true;
            domain = "paperless.${config.settings.homelab.domain}";
            address = "127.0.0.1";
            port = 28981;

            database.createLocally = true;
            exporter.enable = true;
            configureTika = true;
            tesseractLanguages = null;

            environmentFile = config.age.secrets.paperless.path;

            settings = {
                PAPERLESS_OCR_LANGUAGE = "eng";
                PAPERLESS_OCR_USER_ARGS = {
                    invalidate_digital_signatures = true;
                };
                PAPERLESS_FILENAME_FORMAT = "{{ created_year }}/{{ created_year }}-{{ created_month }}-{{ created_day }} {{ title }}";

                PAPERLESS_TRUSTED_PROXIES = "127.0.0.1,::1";
                PAPERLESS_PROXY_SSL_HEADER = [
                    "HTTP_X_FORWARDED_PROTO"
                    "https"
                ];
                PAPERLESS_COOKIE_SECURE = true;

                PAPERLESS_APPS = "allauth.socialaccount.providers.openid_connect";
                PAPERLESS_REDIRECT_LOGIN_TO_SSO = true;
                PAPERLESS_DISABLE_REGULAR_LOGIN = true;
            };
        };

        services.gotenberg.port = 3001;

        settings.homelab.vhosts.paperless = {
            port = config.services.paperless.port;
            access = "app";
        };
    };

    # Paperless currently only supports v8 gotenberg
    flake.modules.nixos.gotenbergV8 = { pkgs, ... }: {
        services.gotenberg.package = (pkgs.callPackage ../pkgs/_gotenberg.nix {}).overrideAttrs { doCheck = false; };
        services.gotenberg.libreoffice.package = pkgs.libreoffice;
    };
}
