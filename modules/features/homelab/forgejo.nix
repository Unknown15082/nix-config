{ ... }: {
    flake.modules.nixos.forgejo =
        { lib, config, ... }:
        let
            forgejoDomain = "git.${config.settings.homelab.domain}";
        in
        {
            services.forgejo = {
                enable = true;

                user = "git";
                group = "git";
                lfs.enable = true;
                database = {
                    type = "postgres";
                    user = "git";
                    name = "git";
                };

                settings = {
                    server = {
                        DOMAIN = forgejoDomain;
                        ROOT_URL = "https://${forgejoDomain}";
                        HTTP_ADDR = "127.0.0.1";
                        HTTP_PORT = 3090;
                        SSH_DOMAIN = forgejoDomain;
                        SSH_PORT = 22;
                    };

                    service = {
                        DISABLE_REGISTRATION = false;
                        ALLOW_ONLY_EXTERNAL_REGISTRATION = true;
                        SHOW_REGISTRATION_BUTTON = false;
                        ENABLE_INTERNAL_SIGNIN = false;
                        ENABLE_BASIC_AUTHENTICATION = false;
                        REQUIRE_SIGNIN_VIEW = true;
                    };

                    openid = {
                        ENABLE_OPENID_SIGNIN = false;
                        ENABLE_OPENID_SIGNUP = false;
                    };

                    oauth2_client = {
                        ENABLE_AUTO_REGISTRATION = true;
                        USERNAME = "preferred_username";
                        UPDATE_AVATAR = true;
                        ACCOUNT_LINKING = "login";
                        OPENID_CONNECT_SCOPES = "email profile groups";
                    };

                    session = {
                        COOKIE_SECURE = true;
                    };

                    actions.ENABLED = false;
                };
            };

            users.users.git = {
                isSystemUser = true;
                group = config.services.forgejo.group;
                home = config.services.forgejo.stateDir;
                useDefaultShell = true;
            };
            users.groups.git = { };

            settings.homelab.vhosts.git = {
                port = config.services.forgejo.settings.server.HTTP_PORT;
                access = "app";
            };
        };
}
