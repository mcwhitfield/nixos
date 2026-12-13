{
  self,
  pkgs,
  config,
  lib,
  domain,
  ...
}: let
  inherit (self.lib) mkIf mkOption types;
  inherit (self.lib.attrsets) attrByPath setAttrByPath;
  configKey = [domain "networking" "wifi"];
  cfg = attrByPath configKey {} config;
in {
  options = setAttrByPath configKey {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Enable Wi-fi configuration & support via NetworkManager.
      '';
    };
  };

  config = mkIf (cfg.enable) {
    ${domain} = {
      admins.extraSettings.extraGroups = ["networkmanager"];
      persist.directories = [
        "/etc/NetworkManager/system-connections"
        "/var/lib/NetworkManager"
      ];
    };
    boot.extraModprobeConfig = "options iwlmvm power_scheme=1";
    boot.kernel.sysctl."net.ipv4.tcp_mtu_probing" = 1;
    environment.systemPackages = [pkgs.wirelesstools];
    networking.networkmanager.enable = true;
    networking.networkmanager.wifi.powersave = false;
    networking.networkmanager.settings."connection-wifi-mtu" = {
      "match-device" = "type:wifi";
      "wifi.mtu" = 1300;
    };
    systemd.services.NetworkManager-wait-online.enable = lib.mkForce false;
  };
}
