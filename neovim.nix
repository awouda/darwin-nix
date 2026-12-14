{ pkgs, ... }:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withRuby = false;
    withNodeJs = true;
    withPython3 = true;

    # Needed for Telescope live_grep and fast file finding
    extraPackages = with pkgs; [
      ripgrep
      fd
    ];

    # 1. Plugins (Keeping tokyonight-nvim for full syntax colors)
    plugins = with pkgs.vimPlugins; [
      tokyonight-nvim
      nvim-lspconfig
      plenary-nvim
      telescope-nvim
      harpoon2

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

    # 2. Lua Setup: Tokyonight syntax + lifted Rex background
    initLua = ''
      vim.g.mapleader = ","
      vim.opt.termguicolors = true

      -- Start Treesitter natively
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "java", "rust", "scala", "go", "javascript", "typescript", "nix", "lua", "bash" },
        callback = function()
          pcall(vim.treesitter.start)
        end
      })

      -- Custom granular highlights + lifted Rex background
      local function apply_theme_overrides()
        local hl = vim.api.nvim_set_hl
        local is_light = (vim.o.background == "light")

        -- Lift editor & gutter backgrounds so Rex's exact window background shows through
        for _, group in ipairs({ "Normal", "NormalNC", "SignColumn", "EndOfBuffer", "LineNr" }) do
          local existing = vim.api.nvim_get_hl(0, { name = group, link = false })
          existing.bg = nil
          existing.ctermbg = nil
          hl(0, group, existing)
        end

        -- Keep your custom syntax highlights adapted for light and dark
        hl(0, "@attribute", { fg = is_light and "#8c6c3e" or "#e0af68", bold = true })           -- @Component
        hl(0, "@keyword.modifier", { fg = is_light and "#7847bd" or "#bb9af7", italic = true })  -- public, static
        hl(0, "@type.qualifier", { fg = is_light and "#007197" or "#7dcfff" })                   -- final
        hl(0, "@constant", { fg = is_light and "#b15c00" or "#ff9e64", bold = true })            -- JOB_KEY
      end

      -- Sync Tokyonight variant with Rex's terminal background (OSC 11 / vim.o.background)
      local function sync_with_terminal()
        local target_scheme = (vim.o.background == "dark") and "tokyonight-night" or "tokyonight-day"
        if vim.g.colors_name ~= target_scheme then
          vim.cmd.colorscheme(target_scheme)
        end
        apply_theme_overrides()
      end

      local theme_group = vim.api.nvim_create_augroup("SyncTerminalBg", { clear = true })

      vim.api.nvim_create_autocmd("ColorScheme", {
        group = theme_group,
        callback = apply_theme_overrides,
      })

      vim.api.nvim_create_autocmd("OptionSet", {
        pattern = "background",
        group = theme_group,
        callback = sync_with_terminal,
      })

      sync_with_terminal()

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

      -- Harpoon 2 Setup & Keybindings
      local harpoon = require("harpoon")
      harpoon:setup()

      vim.keymap.set("n", "<leader>m", function() harpoon:list():add() end)
      vim.keymap.set("n", "<C-e>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)

      vim.keymap.set("n", "<C-1>", function() harpoon:list():select(1) end)
      vim.keymap.set("n", "<C-2>", function() harpoon:list():select(2) end)
      vim.keymap.set("n", "<C-3>", function() harpoon:list():select(3) end)
      vim.keymap.set("n", "<C-4>", function() harpoon:list():select(4) end)
    '';

    # 3. Vim-style extra config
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

      " Kopiëren binnen (...), {...}, "...", [...] en '...'
      nnoremap <leader>ch yi(
      nnoremap <leader>ca yi{
      nnoremap <leader>cq yi"
      nnoremap <leader>cv yi[
      nnoremap <leader>cs yi'

      " Deleten (knippen) binnen (...), {...}, "...", [...] en '...'
      nnoremap <leader>dh di(
      nnoremap <leader>da di{
      nnoremap <leader>dq di"
      nnoremap <leader>dv di[
      nnoremap <leader>ds di'

      " Buffer navigatie
      nnoremap <S-h> :bprevious<CR>
      nnoremap <S-l> :bnext<CR>

      " Auto-format Nix on save
      autocmd BufWritePost *.nix silent! !nixpkgs-fmt %

      " JSON formatting helper
      command! FormatJSON %!${pkgs.jq}/bin/jq .
      nnoremap <leader>j :FormatJSON<CR>
    '';
  };
}