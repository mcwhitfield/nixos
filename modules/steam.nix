{
  self,
  config,
  pkgs,
  domain,
  ...
}: let
  inherit (self.lib) mkIf mkOption types;
  inherit (self.lib.attrsets) attrByPath setAttrByPath;
  configKey = [domain "steam"];
  cfg = attrByPath configKey {} config;
in {
  options = setAttrByPath configKey {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Enable Steam installation on the system.
      '';
    };
  };

  config = mkIf (cfg.enable) {
    boot.kernelModules = ["ntsync"];
    boot.kernel.sysctl."kernel.split_lock_mitigate" = 0;
    hardware.xone.enable = true;
    hardware.xpadneo.enable = true;
    programs.gamemode.enable = true;
    programs.steam = {
      enable = true;
      gamescopeSession.enable = true;
      protontricks.enable = true;
      extraCompatPackages = [pkgs.proton-ge-bin];
    };
    environment.systemPackages = with pkgs; [
      vulkan-tools
    ];
    ${domain}.nix.unfreePackages = [
      "steam"
      "steam-original"
      "steam-run"
      "steam-unwrapped"
      "xone-dongle-firmware"
    ];
  };
}
