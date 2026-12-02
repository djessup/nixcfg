# Interactive shell: zsh (primary) + bash, aliases, prompt, tmux and everyday CLI utilities.
{
  config,
  pkgs,
  user,
  ...
}:
{
  programs = {
    zsh = {
      enable = true;
      # home-manager's zsh runs compinit (cached, see zsh.nix); don't run it a second time from /etc/zshrc
      enableGlobalCompInit = false;
    };
    bash.completion.enable = true;
    man.enable = true;
    nix-index.enable = true; # command-not-found via nix-index

    tmux = {
      enable = true;
      enableMouse = true;
      enableFzf = true;
      enableVim = true;
      enableSensible = true;
      extraConfig = ''
        set -g status-right '#[fg=black,bg=color15] #{cpu_percentage}  %H:%M '
        run-shell ${pkgs.tmuxPlugins.cpu}/share/tmux-plugins/cpu/cpu.tmux
      '';
    };
  };

  environment.variables = {
    SHELL = "${pkgs.zsh}/bin/zsh";
    USER_HOME = config.users.users.${user}.home;
    ZDOTDIR = config.users.users.${user}.home;
  };

  home-manager.users.${user} = {
    imports = [
      ./zsh.nix
      ./bash.nix
      ./tools.nix
    ];

    home = {
      file.".inputrc".source = ./inputrc;

      sessionPath = [
        "$HOME/.local/bin"
        "$HOME/.lmstudio/bin"
      ];

      shellAliases = {
        ".." = "cd ..";
        "..." = "cd ../..";
        ls = "eza --icons";
        ll = "eza -lah --icons --git";
        tree = "eza --tree --icons";
        watch = "hwatch";
      };

      packages = with pkgs; [
        btop # Resource monitor
        dos2unix
        dust # Disk usage analyzer
        fd # Fast find
        fortune
        gawkInteractive
        glow # Markdown renderer
        htop
        hwatch # Modern watch
        jq
        lolcat
        ncdu # Disk usage analyzer
        neo-cowsay
        ripgrep
        superfile # TUI file manager
        tree
        watch
        yq
        zsh-better-npm-completion
        zsh-completions
        zsh-fzf-history-search
        zsh-fzf-tab
      ];
    };
  };
}
