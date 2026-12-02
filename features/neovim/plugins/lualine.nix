{
  programs.nixvim.plugins.lualine = {
    enable = true;

    settings = {
      extensions = [ "fzf" ];
      globalstatus = true;

      # +-------------------------------------------------+
      # | A | B | C                             X | Y | Z |
      # +-------------------------------------------------+
      sections = {
        lualine_a = [ "mode" ];
        lualine_b = [ "branch" ];
        lualine_c = [
          "filename"
          "diff"
        ];

        lualine_x = [
          "diagnostics"

          # Show active language server
          {
            __raw = builtins.readFile ../lua/lsp-client-name.lua;
            color = {
              fg = "#ffffff";
            };
          }

          # Add macro recording status to lualine_x section
          {
            __raw = builtins.readFile ../lua/macro-recording.lua;
            color = {
              fg = "#ff0000"; # Red color to make it noticeable
            };
          }
          "encoding"
          "fileformat"
          "filetype"
        ];
      };
    };
  };
}
