# Dev-shell bootstrap scripts, kept as standalone files next to this module.
{
  home.file = {
    ".dev_shell_init".source = ./dev_shell_init.zsh;
    ".dev_aliases".source = ./dev_aliases.sh;
    ".envrc-template".source = ./envrc-template;
  };

  home.sessionVariables.DEV_SHELL_INIT = "$HOME/.dev_shell_init";
}
