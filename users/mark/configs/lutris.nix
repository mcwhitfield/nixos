{
  self,
  pkgs,
  config,
  osConfig,
  domain,
  ...
}: {
  config = self.lib.mkIf (osConfig.${domain}.workstation.enable) {
    home.persistDirs = [
      "${config.xdg.configHome}/lutris"
      "${config.xdg.dataHome}/lutris"
    ];
    home.packages = with pkgs; [
      lutris-free
      wine
    ];
  };
}
