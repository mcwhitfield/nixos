{
  self,
  config,
  osConfig,
  domain,
  ...
}: let
  inherit (self.lib) mkOption types;
  inherit (self.lib.strings) removePrefix;
  homeDir = config.home.homeDirectory;
  persistMount = osConfig.${domain}.persist.mounts.root;
in {
  options.home.persistDirs = mkOption {
    type = types.listOf types.str;
    default = [];
  };
  config.home.persistence.${persistMount} = {
    directories = map (removePrefix "${homeDir}/") config.home.persistDirs;
  };
}
