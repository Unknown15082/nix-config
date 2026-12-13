{ ... }: {
    flake.modules.nixos.silverbullet = { config, ... }: {
        services.silverbullet = {
            enable = true;
            listenAddress = "127.0.0.1";
            listenPort = 7002;
        };

        settings.homelab.vhosts.notes = {
            port = config.services.silverbullet.listenPort;
            access = "forwardauth";
            bypass = [
                "/service_worker.js"
                "/.client/*"
            ];
        };
    };
}
