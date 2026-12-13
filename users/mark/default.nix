{
  self,
  pkgs,
  config,
  osConfig,
  domain,
  ...
}: let
  inherit (builtins) filter;
  inherit (self.lib.filesystem) listFilesRecursive;
  inherit (self.lib.lists) flatten;
  inherit (self.lib.strings) hasSuffix;
  user = "mark";
  homeDir = "/home/${user}";
  userConfigs = filter (hasSuffix ".nix") (listFilesRecursive ./configs);
in {
  imports = flatten [self.homeModules.default userConfigs];

  config = {
    _module.args = {
      inherit user;
    };
    ${domain} = {
      gpg.enable = true;
    };
    accounts.email.accounts.${user} = {
      address = "${user}@${osConfig.networking.domain}";
      primary = true;
    };
    home = {
      username = user;
      homeDirectory = homeDir;
      stateVersion = "23.11";
      packages = with pkgs; [
        nix-output-monitor
        ranger
      ];
      persistDirs = with config.xdg;
        [
          "${homeDir}/.factorio"
          "${homeDir}/.gnupg"
          "${homeDir}/.pki"
          "${homeDir}/.ssh"
          "${homeDir}/.steam"
          "${cacheHome}/mesa_shader_cache"
          "${cacheHome}/mesa_shader_cache_db"
          "${dataHome}/keyrings"
          "${dataHome}/Steam" # TODO: sux
          "${configHome}/heroic"
        ]
        ++ self.lib.optionals osConfig.${domain}.workstation.enable [
          "${homeDir}/.antigravity-ide"
          "${homeDir}/.gemini"
          "${configHome}/antigravity"
          "${configHome}/Antigravity IDE"
          "${configHome}/cpupower_gui"
          "${configHome}/dconf"
          "${stateHome}/wireplumber"
        ];
    };
    programs = {
      lsd.enable = true;
    };
    systemd.user.startServices = true;
  };
}
