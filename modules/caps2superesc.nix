{
  self,
  config,
  domain,
  ...
}: let
  inherit (self.lib) mkIf mkOption types;
  inherit (self.lib.attrsets) attrByPath setAttrByPath;
  configKey = [domain "caps2superesc"];
  cfg = attrByPath configKey {} config;
in {
  options = setAttrByPath configKey {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Enable keyd configured to replace the Caps Lock key with Esc (when tapped) or
        Super/Meta (when held).
      '';
    };
  };

  config = mkIf (cfg.enable) {
    services.keyd = {
      enable = true;
      keyboards.default = {
        ids = ["*"];
        settings.main = {
          capslock = "overload(meta, esc)";
        };
      };
    };
  };
}
