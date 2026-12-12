{
  self,
  domain,
  osConfig,
  ...
}: {
  config = self.lib.mkIf (osConfig.${domain}.workstation.enable) {
    # Home Manager manages the wpaperd systemd user unit automatically when enabled.
    services.wpaperd = {
      enable = false;
      settings = {
        default = {
          duration = "30m";
        };
      };
    };
  };
}
