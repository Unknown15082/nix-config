{ self, inputs, ... }: {
    flake.modules.nixos.caddy =
        {
            lib,
            config,
            pkgs,
            ...
        }:
        let
            inherit (lib) mkOption types;
            cfg = config.settings.homelab;

            vhostType = types.submodule (
                { name, ... }: {
                    options = {
                        host = mkOption {
                            type = types.str;
                            default = "${name}.${cfg.domain}";
                        };
                        port = mkOption { type = types.port; };
                        access = mkOption {
                            type = types.enum [
                                "public"
                                "app"
                                "forwardauth"
                            ];
                        };
                        bypass = mkOption {
                            type = types.listOf types.str;
                            default = [ ];
                        };
                    };
                }
            );

            accessLog = ''
                output file /var/log/caddy/access.log {
                    mode 0640
                }
                format json
            '';

            rproxy = v: "reverse_proxy 127.0.0.1:${toString v.port}";
            mkSite =
                v:
                lib.concatStringsSep "\n" [
                    (lib.optionalString (v.bypass != [ ]) ''
                        @bypass path ${lib.concatStringsSep " " v.bypass}
                        handle @bypass {
                            ${rproxy v}
                        }
                    '')
                    ''
                        handle {
                            ${lib.optionalString (v.access == "forwardauth") "import forwardauth"}
                            ${rproxy v}
                        }
                    ''
                ];
        in
        {
            options.settings.homelab = {
                domain = mkOption { type = types.str; };
                vhosts = mkOption {
                    type = types.attrsOf vhostType;
                    default = { };
                };
            };

            config = {
                age.secrets.cloudflare = {
                    file = inputs.secrets + "/cloudflare.age";
                    mode = "400";
                    owner = config.services.caddy.user;
                    group = config.services.caddy.group;
                };

                services.caddy = {
                    enable = true;
                    package = pkgs.caddy.withPlugins {
                        plugins = [ "github.com/caddy-dns/cloudflare@v0.2.4" ];
                        hash = "sha256-rpvV/CHi6aqTqJbMtoSDuOUIENkhOdXwbOiXtOkJEmw=";
                    };

                    environmentFile = config.age.secrets.cloudflare.path;
                    globalConfig = ''
                        acme_dns cloudflare {env.CF_API_TOKEN}
                    '';
                    extraConfig = ''
                        (forwardauth) {
                            forward_auth 127.0.0.1:3000 {
                                uri /api/auth/caddy
                            }
                        }
                    '';
                    virtualHosts = {
                        "*.${cfg.domain}" = {
                            extraConfig = "abort";
                            logFormat = accessLog;
                        };
                    }
                    // lib.mapAttrs' (
                        _: v:
                        lib.nameValuePair v.host {
                            extraConfig = mkSite v;
                            logFormat = accessLog;
                        }
                    ) cfg.vhosts;
                };
            };
        };

    flake.modules.nixos.caddyTestHost = { config, ... }: {
        services.caddy.virtualHosts."hello.${config.settings.homelab.domain}".extraConfig = ''
            respond "Hello World!~"
        '';
    };

    flake.modules.nixos.caddyAuthHost = { config, ... }: {
        services.caddy.virtualHosts."secret-hello.${config.settings.homelab.domain}".extraConfig = ''
            import forwardauth
            respond "Hello!!!~"
        '';
    };
}
