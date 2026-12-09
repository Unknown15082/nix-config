{ lib, ... }: {
    flake.modules.homeManager.homeMonitors = {
        wayland.windowManager.hyprland.settings = {
            monitor = lib.mkBefore [
                {
                    output = "HDMI-A-1";
                    mode = "preferred";
                    position = "0x0";
                    scale = 1;
                }
            ];
        };
    };
}
