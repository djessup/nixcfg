# Interactive shell tooling: prompt, directory jumping, fuzzy finding, pretty cat/ls.
{
  programs = {
    starship = {
      enable = true;
      enableZshIntegration = true;
    };

    zoxide = {
      enable = true;
      enableZshIntegration = true;
      options = [ "--cmd cd" ];
    };

    fzf = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
    };

    bat = {
      enable = true;
      config.theme = "TwoDark";
    };

    eza.enable = true;
    dircolors.enable = true;
  };
}
