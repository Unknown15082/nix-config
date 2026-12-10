{ self, inputs, ... }: {
    flake.modules.nixos.tinyauth =
        { config, ... }:
        let
            pocketid = config.services.pocket-id.settings.APP_URL;
        in
        {
            age.secrets.tinyauth = {
                file = inputs.secrets + "/tinyauth.age";
                owner = config.services.tinyauth.user;
            };

            services.tinyauth = {
                enable = true;
                environmentFile = config.age.secrets.tinyauth.path;
                settings = {
                    APPURL = "https://auth.${config.settings.homelab.domain}";
                    SERVER_ADDRESS = "127.0.0.1";
                    SERVER_PORT = 3000;

                    AUTH_SECURECOOKIE = true;
                    AUTH_SESSIONEXPIRY = 604800; # 7 days
                    AUTH_TRUSTEDPROXIES = "127.0.0.1";

                    OAUTH_AUTOREDIRECT = "pocketid";

                    OAUTH_PROVIDERS_POCKETID_NAME = "Pocket ID";
                    OAUTH_PROVIDERS_POCKETID_AUTHURL = "${pocketid}/authorize";
                    OAUTH_PROVIDERS_POCKETID_TOKENURL = "${pocketid}/api/oidc/token";
                    OAUTH_PROVIDERS_POCKETID_USERINFOURL = "${pocketid}/api/oidc/userinfo";
                    OAUTH_PROVIDERS_POCKETID_REDIRECTURL = "https://auth.${config.settings.homelab.domain}/api/oauth/callback/pocketid";
                    OAUTH_PROVIDERS_POCKETID_SCOPES = "openid email profile groups";
                };
            };

            settings.homelab.vhosts.auth = {
                port = 3000;
                access = "public";
            };
        };
}
