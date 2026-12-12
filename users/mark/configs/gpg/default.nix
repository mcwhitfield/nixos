{
  self,
  pkgs,
  config,
  domain,
  ...
}: let
  inherit (self.lib) mkIf mkOption types;
  inherit (self.lib.attrsets) attrByPath setAttrByPath;
  configKey = [domain "gpg"];
  cfg = attrByPath configKey {} config;
in {
  options = setAttrByPath configKey {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Enable gpg-agent for SSH.
      '';
    };
  };

  config = mkIf (cfg.enable) {
    home.persistDirs = [
      config.programs.gpg.homedir
      "${config.xdg.dataHome}/ykman"
    ];
    programs.gpg = {
      enable = true;
      homedir = "${config.xdg.configHome}/gnupg";
      mutableKeys = false;
      mutableTrust = false;
      # Share smartcard access through pcscd instead of exclusively claiming the USB CCID interface.
      scdaemonSettings = {
        disable-ccid = true;
      };
      publicKeys = [
        {
          source = self.secrets."gpg-mark.pub";
          trust = 5;
        }
      ];
    };
    services.gpg-agent = {
      enable = true;
      enableFishIntegration = true;
      enableSshSupport = true;
      pinentry.package = pkgs.pinentry-qt;
      sshKeys = ["58794282C1DB5CE484DC83336CDC1065109E9D2B"];
    };
  };
}
