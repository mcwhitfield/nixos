{
  self,
  config,
  domain,
  ...
}: let
  inherit (self.lib) mkDefault mkIf mkOption types;
  inherit (self.lib.attrsets) attrByPath setAttrByPath;
  configKey = [domain "networking" "ssh"];
  cfg = attrByPath configKey {} config;
in {
  options = setAttrByPath configKey {
    enable = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Configure a standard SSH setup for hosts on ${domain}.
      '';
    };
  };

  config = mkIf (cfg.enable) {
    security.pam.sshAgentAuth = {
      enable = true;
      authorizedKeysFiles = map toString config.${domain}.admins.publicKeys.paths;
    };
    # Avoid starting a second ssh-agent when Home Manager's gpg-agent provides SSH support.
    programs.ssh.startAgent = mkDefault (!config.${domain}.home-manager.enable);
    services.openssh = {
      enable = true;
      startWhenNeeded = false;
      settings = {
        PasswordAuthentication = false;
        X11Forwarding = false;
        KbdInteractiveAuthentication = false;
      };
      allowSFTP = false;
      extraConfig = ''
        AllowTcpForwarding yes
        AllowStreamLocalForwarding no
        AuthenticationMethods publickey
      '';
    };
  };
}
