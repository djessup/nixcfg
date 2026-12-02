{
  programs.nixvim = {
    highlight.Todo = {
      fg = "Blue";
      bg = "Yellow";
    };

    match.TODO = "TODO";

    keymaps = [
      {
        mode = "n";
        key = "<C-t>";
        action.__raw = builtins.readFile ./lua/live-grep-todo.lua;
        options.silent = true;
      }
    ];
  };
}
