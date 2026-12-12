{
  self,
  domain,
  config,
  osConfig,
  pkgs,
  # tokyonight,
  ...
}: let
  inherit (builtins) concatStringsSep;
  inherit (self.lib.flakes) runtimePath;
  inherit (self.lib.lists) flatten;
in {
  config = self.lib.mkIf (osConfig.${domain}.workstation.enable) {
    gtk = {
      enable = true;
      font = {
        package = pkgs.font-awesome_5;
        name = "v5";
      };
      # iconTheme = {
      #   package = pkgs.tokyo-night-gtk;
      #   name = "dark";
      # };
      # theme = {
      #   package = pkgs.tokyo-night-gtk;
      #   name = "dark-b";
      # };
    };
    home.keyboard.options = [];
    home.packages = flatten (with pkgs; [
      brightnessctl
      pamixer
      qt6.qtwayland
      # xdg-desktop-portal-hyprland
    ]);
    programs = {
      wofi.enable = true;
    };
    services = {
      dunst.enable = true;
      playerctld.enable = true;
    };
    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;
      configType = "lua";
      systemd.enable = true;
      xwayland.enable = true;
      extraLuaFiles.base.content = runtimePath config ./base.lua;
      settings.config.input.kb_options = concatStringsSep "," config.home.keyboard.options;
    };

    xdg.configFile = {
      # "gtk-3.0".source = "${tokyonight}/.config/gtk-3.0";
      # "wofi".source = "${tokyonight}/.config/wofi";
    };
  };
}
