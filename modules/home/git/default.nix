{
  pkgs,
  nixosConfig,
  ...
}:
{
  home.packages = with pkgs; [
    git-extras
    git-revise
  ];

  programs.git = {
    enable = true;
    lfs.enable = true;
    ignores = [
      ".claude/"
      ".codex/"
      ".grok/"
    ];
    signing = {
      format = "openpgp";
      key = "313F67D1EAB770F9";
      signByDefault = true;
    };
    maintenance = {
      enable = !nixosConfig.my.economInternetTraffic;
      repositories = [ "/home/perchun/dev/nixpkgs/master" ];
    };
    settings = {
      user = {
        name = "Perchun Pak";
        email = "git@perchun.it";
      };

      init.defaultBranch = "main";
      credential.helper = "store";
      push.autoSetupRemote = true;
      pull.rebase = true;
      branch.sort = "-committerdate";
      url = {
        "ssh://git@github.com/" = {
          insteadOf = [ "https://github.com/" ];
        };
        "ssh://git@gitlab.com/" = {
          insteadOf = [ "https://gitlab.com/" ];
        };
        "ssh://git@git.alteryx.com/" = {
          insteadOf = [ "https://git.alteryx.com/" ];
        };
        "ssh://git@git-ssh.lab.pupa.observer/" = {
          insteadOf = [ "https://git.lab.pupa.observer/" ];
        };
      };
      tag.gpgSign = false;

      git-extras = {
        get.clone-path = "~/dev";
      };
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options.true-color = "always";
  };
}
