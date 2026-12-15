{ self, ... }: {
    flake.modules.nixos.postgres = { pkgs, ... }: {
        services.postgresql = {
            package = pkgs.postgresql_17;
        };
    };

    flake.modules.nixos.mysql = { pkgs, ... }: {
        services.mysql = {
            package = pkgs.mariadb_118;
            settings.mysqld.bind-address = "127.0.0.1";
        };
    };

    flake.modules.nixos.databases = {
        imports = with self.modules.nixos; [
            postgres
            mysql
        ];
    };
}
