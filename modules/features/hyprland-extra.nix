{ self, ... }: {
    flake.modules.nixos.hyprlock = {
        security.pam.services.hyprlock = { };

        home-manager.sharedModules = [
            self.modules.homeManager.hyprlock
        ];
    };

    flake.modules.homeManager.hyprlock = {
        programs.hyprlock = {
            enable = true;
            settings = {
                background = {
                    path = "screenshot";
                    blur_passes = 3;
                };

                input-field = {
                    size = "20%, 5%";
                    outline_thickness = 2;

                    inner_color = "rgba(0, 0, 0, 0.0)";
                    outer_color = "rgba(a6e3a1ee) rgba(89dcebee) 45deg";
                    check_color = "rgba(f9e2afee)";
                    fail_color = "rgba(f38ba8ee)";
                    font_color = "rgba(cdd6f4ff)";
                };
            };
        };
    };

    flake.modules.homeManager.hypridle =
        { pkgs, lib, ... }:
        let
            brightnessctl = lib.getExe pkgs.brightnessctl;
        in
        {
            services.hypridle = {
                enable = true;
                settings = {
                    general = {
                        lock_cmd = "pidof hyprlock || hyprlock";
                        before_sleep_cmd = "loginctl lock-session";
                        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
                    };

                    listener = [
                        {
                            timeout = 600;
                            on-timeout = "${brightnessctl} -s set 30";
                            on-resume = "${brightnessctl} -r";
                        }
                        {
                            timeout = 900;
                            on-timeout = "loginctl lock-session";
                        }
                        {
                            timeout = 930;
                            on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"disable\" })'";
                            on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })' && ${brightnessctl} -r";
                        }
                    ];
                };
            };
        };

    flake.modules.homeManager.hyprpaper = {
        services.hyprpaper = {
            enable = true;
            settings = {
                splash = false;
                wallpaper = [
                    {
                        monitor = "";
                        path = "${self}/assets/wallpapers/wallhaven_white_mountain.png";
                    }
                ];
            };
        };

        settings.hyprland.autoStart = [ "hyprpaper" ];

        wayland.windowManager.hyprland.settings = {
            layer_rule = [
                {
                    name = "wallpaper-fade";
                    match = {
                        namespace = "^hyprpaper$";
                    };
                    animation = "fade";
                }
            ];
        };
    };

    flake.modules.homeManager.darkWallpaper = {
        services.hyprpaper.settings.wallpaper = self.lib.mkModified [
            {
                monitor = "";
                path = "${self}/assets/wallpapers/wallhaven_dark_mountains.png";
            }
        ];
    };

    flake.modules.homeManager.mako = {
        services.mako = {
            enable = true;
            settings = {
                layer = "overlay";
                default-timeout = 10000; # 10000ms = 10s
            };
        };
    };

    flake.modules.homeManager.clipboard = { pkgs, ... }: {
        home.packages = [
            pkgs.wl-clipboard
            # TODO: cliphist or other clipboard manager
        ];
    };
}
