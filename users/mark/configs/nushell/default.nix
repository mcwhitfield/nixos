{config, ...}: {
  programs.nushell = {
    enable = true;
    loadSessionVariables = false;
    environmentVariables = config.home.sessionVariables;
    configFile.source = ./config.nu;
  };
}
