{config, ...}: {
  programs.difftastic = {
    enable = true;
    git.enable = true;
  };
  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      user = {
        name = "Mark Whitfield";
        email = config.accounts.email.accounts.mark.address;
      };
    };
    signing = {
      signByDefault = true;
      key = null;
    };
  };
}
