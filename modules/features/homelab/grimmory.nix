{ self, inputs, ... }: {
    flake.modules.nixos.grimmory = { config, ... }: {
        imports = [
            self.modules.nixos.grimmoryCrowdsecBypass
        ];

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

            database = {
                createLocally = true;
                passwordFile = config.age.secrets.grimmory-db-pw.path;
            };
        };

        settings.homelab.vhosts.books = {
            port = config.services.grimmory.port;
            access = "forwardauth";
            bypass = [
                "/api/*"
            ];
        };
    };

    flake.modules.nixos.grimmoryCrowdsecBypass = {
        services.crowdsec.settings.parsers.s02Enrich = [
            {
                name = "custom/grimmory-opds-probe";
                description = "Ignore OPDS requests with no credentials";
                filter = "evt.Meta.service == 'http' && evt.Parsed.program startsWith 'caddy'";
                whitelist = {
                    reason = "OPDS client checking login type";
                    expression = [
                        "evt.Meta.sub_type == 'auth_fail' && evt.Meta.target_fqdn == 'books.huytran.me' && evt.Parsed.request startsWith '/api/v1/opds' && get(evt.Unmarshaled.caddy.request.headers, 'Authorization') == nil"
                    ];
                };
            }
        ];
    };
}
