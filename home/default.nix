{ pkgs, username, ... }: {
  home.username = username;
  home.homeDirectory = "/Users/${username}";
  home.stateVersion = "26.11";

  # 普段使う CLI ツールはすべてここに集約
  home.packages = with pkgs; [
    ripgrep
    eza
    fd
    jq
    tree
    wget
  ];

  programs = {

    bash = {
      enable = true;
      enableCompletion = true;
      historyControl = [ "ignoreboth" "erasedups" ];
      historySize = 10000000;
      historyFileSize = 10000000;
      shellOptions = [
        "histappend"
        "checkwinsize"
        "globstar"
      ];
      sessionVariables = {
        EDITOR = "nvim";
      };
      profileExtra = ''
        [ -r ~/.bashrc ] && . ~/.bashrc
      '';
    };

    bat = {
      enable = true;
      extraPackages = with pkgs.bat-extras; [
        batdiff
        batman
        batgrep
        batwatch
      ];
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    fzf = {
      enable = true;
      enableBashIntegration = true;
      changeDirWidget = {
        command = "fd --type d --hidden --follow --exclude .git";
        options = [ "--preview 'tree -C {} | head -200'" ];
      };
    };

    git = {
      enable = true;
      settings = {
        init.defaultBranch = "main";
        pull.rebase = true;
        core.editor = "nvim";
      };
    };

    home-manager.enable = true;

    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };

    starship = {
      enable = true;
      enableBashIntegration = true;
    };

    zellij.enable = true;

    zoxide = {
      enable = true;
      options = [ "--cmd cd" ];
    };
  };
}
