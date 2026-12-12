{...}: {
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
        ForwardAgent = true;
      };
      "git.github.com" = {
        Hostname = "github.com";
        User = "git";
      };
    };
  };
}
