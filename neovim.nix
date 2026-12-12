{ pkgs, ... }:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withNodeJs = true;
    withPython3 = true;

    # Needed for Telescope live_grep and fast file finding
    extraPackages = with pkgs; [
      ripgrep
      fd
    ];

    # 1. The Plugins (Now including the base plugin explicitly)
    plugins = with pkgs.vimPlugins; [
      tokyonight-nvim
      nvim-lspconfig
      plenary-nvim
      telescope-nvim
      harpoon2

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
      -- Zorg dat "," al bekend is vóór de Lua-keymaps worden aangemaakt
      vim.g.mapleader = ","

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

      -- Telescope Setup & Keybindings
      local builtin = require('telescope.builtin')
      vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
      vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
      vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
      vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })

      -- Harpoon 2 Setup & Keybindings (,m instead of ,a to avoid clashing with your {...} paste)
      local harpoon = require("harpoon")
      harpoon:setup()

      vim.keymap.set("n", "<leader>m", function() harpoon:list():add() end)
      vim.keymap.set("n", "<C-e>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)

      vim.keymap.set("n", "<C-1>", function() harpoon:list():select(1) end)
      vim.keymap.set("n", "<C-2>", function() harpoon:list():select(2) end)
      vim.keymap.set("n", "<C-3>", function() harpoon:list():select(3) end)
      vim.keymap.set("n", "<C-4>", function() harpoon:list():select(4) end)
    '';

    # 3. Your Vim-style extra config (gelijkgetrokken met IdeaVim)
    extraConfig = ''
      let mapleader = ","
      set clipboard+=unnamedplus
      set number
      set relativenumber

      " Your S key for system clipboard
      nnoremap S "+y
      vnoremap S "+y

      " Gewoon plakken over een visuele selectie zonder je register te verliezen
      xnoremap p "_dP

      " Plakken binnen (...), {...}, "...", [...] en '...' met behoud van yank/delete-register
      nnoremap <leader>h "_ci(<C-r>"<Esc>
      nnoremap <leader>a "_ci{<C-r>"<Esc>
      nnoremap <leader>q "_ci"<C-r>"<Esc>
      nnoremap <leader>v "_ci[<C-r>"<Esc>
      nnoremap <leader>s "_ci'<C-r>"<Esc>

      " Kopiëren binnen (...), {...}, "...", [...] en '...' (vervang yi door vi als je alleen wilt selecteren)
      nnoremap <leader>ch yi(
      nnoremap <leader>ca yi{
      nnoremap <leader>cq yi"
      nnoremap <leader>cv yi[
      nnoremap <leader>cs yi'

      " Deleten (knippen) binnen (...), {...}, "...", [...] en '...' — gebruik "_di(...) als je je klembord wilt behouden
      nnoremap <leader>dh di(
      nnoremap <leader>da di{
      nnoremap <leader>dq di"
      nnoremap <leader>dv di[
      nnoremap <leader>ds di'

      " Auto-format Nix on save
      autocmd BufWritePost *.nix silent! !nixpkgs-fmt %

      " JSON formatting helper
      command! FormatJSON %!${pkgs.jq}/bin/jq .
      nnoremap <leader>j :FormatJSON<CR>
    '';
  };
}
