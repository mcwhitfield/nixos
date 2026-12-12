{
  self,
  domain,
  config,
  osConfig,
  pkgs,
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
        package = pkgs.noto-fonts;
        name = "Noto Sans 10";
      };
      iconTheme = {
        package = pkgs.adwaita-icon-theme;
        name = "Adwaita";
      };
      theme = {
        package = pkgs.tokyonight-gtk-theme;
        name = "Tokyonight-Dark";
      };
      gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
      gtk4 = {
        theme = null;
        extraConfig.gtk-application-prefer-dark-theme = true;
      };
    };
    home.keyboard.options = [];
    home.packages = flatten (with pkgs; [
      brightnessctl
      font-awesome
      networkmanagerapplet
      pamixer
      qt6.qtwayland
    ]);
    programs = {
      wofi.enable = true;
    };
    services = {
      blueman-applet.enable = osConfig.services.blueman.enable;
      dunst.enable = true;
      hyprpolkitagent.enable = true;
      network-manager-applet.enable = osConfig.${domain}.networking.wifi.enable;
      playerctld.enable = true;
    };
    # Pass --indicator to nm-applet so it renders in Waybar's StatusNotifierItem tray.
    xsession.preferStatusNotifierItems = true;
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
  };
}
