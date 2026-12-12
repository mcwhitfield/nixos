{
  self,
  pkgs,
  config,
  domain,
  ...
}: let
  inherit (self.lib) getName mkIf mkOption types;
  inherit (self.lib.attrsets) attrByPath setAttrByPath;
  configKey = [domain "nix"];
  cfg = attrByPath configKey {} config;
in {
  options = setAttrByPath configKey {
    enable = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Standard Nix config for ${domain} hosts.
      '';
    };
    unfreePackages = mkOption {
      type = types.listOf types.str;
      default = [];
      description = ''
        Package names allowed by `nixpkgs.config.allowUnfreePredicate`.
      '';
    };
  };

  config = mkIf (cfg.enable) {
    nix = {
      channel.enable = false;
      gc = {
        automatic = true;
        dates = "weekly";
        persistent = true;
        options = "--delete-older-than 30d";
      };
      optimise = {
        automatic = true;
        dates = ["weekly"];
      };
      registry.nixpkgs.to = {
        type = "path";
        path = pkgs.path;
      };
      package = pkgs.nixVersions.stable;
      settings = rec {
        allowed-users = ["@wheel"];
        auto-optimise-store = true;
        experimental-features = ["nix-command" "flakes"];
        trusted-users = allowed-users;
      };
      sshServe = {
        keys = config.${domain}.admins.publicKeys.texts;
        write = true;
      };
    };
    nixpkgs.config = {
      allowUnfree = false;
      allowUnfreePredicate = pkg: builtins.elem (getName pkg) cfg.unfreePackages;
    };
    services.journald.settings.Journal = {
      SystemMaxUse = "500M";
    };
  };
}
