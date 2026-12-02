{ pkgs, ... }:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withNodeJs = true;
    withPython3 = true;

    # 1. The Plugins (Now including the base plugin explicitly)
    plugins = with pkgs.vimPlugins; [
      tokyonight-nvim
      nvim-lspconfig

      # We add the base plugin AND the parsers
      nvim-treesitter
      (nvim-treesitter.withPlugins (p: with p; [
        java
        rust
        scala
        go
        javascript
        typescript
        nix
        lua
        bash
      ]))

      nvim-jdtls
      nvim-metals
      rustaceanvim
    ];

    # 2. Replicating your Ryzen Lua Setup
    initLua = ''
      -- Start Treesitter natively (Replaces the broken .setup call)
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "java", "rust", "scala", "go", "javascript", "typescript", "nix", "lua", "bash" },
        callback = function()
          pcall(vim.treesitter.start)
        end
      })

      -- Apply Tokyonight
      vim.cmd.colorscheme "tokyonight-night"

      -- Your custom granular highlights
      local hl = vim.api.nvim_set_hl
      hl(0, "@attribute", { fg = "#e0af68", bold = true })           -- @Component
      hl(0, "@keyword.modifier", { fg = "#bb9af7", italic = true })  -- public, static
      hl(0, "@type.qualifier", { fg = "#7dcfff" })                   -- final
      hl(0, "@constant", { fg = "#ff9e64", bold = true })            -- JOB_KEY

      -- Modern LSP (0.11 Style)
      if vim.lsp.enable then
         vim.lsp.enable('pyright')
         vim.lsp.enable('ts_ls')
         vim.lsp.enable('gopls')
         vim.lsp.enable('rust_analyzer')
      end

      -- Keybindings
      vim.keymap.set('n', 'gd', vim.lsp.buf.definition)
      vim.keymap.set('n', 'K', vim.lsp.buf.hover)
      vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename)
    '';

    # 3. Your Vim-style extra config
    extraConfig = ''
      set clipboard+=unnamedplus
      set number
      set relativenumber

      " Your S key for system clipboard
      nnoremap S "+y
      vnoremap S "+y

      " Auto-format Nix on save
      autocmd BufWritePost *.nix silent! !nixpkgs-fmt %

      let mapleader = ","

      " JSON formatting helper
      command! FormatJSON %!${pkgs.jq}/bin/jq .
      nnoremap <leader>j :FormatJSON<CR>
    '';
  };
}