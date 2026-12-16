{ pkgs, lib, config, ... }:
{
  imports = [
    ./neovim.nix
    ./aerospace.nix
    ./apps.nix
  ];

  home.stateVersion = "25.11";

  programs.java = {
    enable = true;
    package = pkgs.jdk21;
  };

  home.file."Library/Application Support/gitui/theme.ron".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/gitui/theme.ron";
  home.file.".docker/cli-plugins/docker-buildx".source = "${pkgs.docker-buildx}/libexec/docker/cli-plugins/docker-buildx";


  ### aider setup
  home.packages = with pkgs; [
    aider-chat
  ];

  home.sessionVariables = {
    OLLAMA_API_BASE = "http://wojo-ai-server:11434";
  };

  home.file.".aider.conf.yml".text = ''
    model: ollama_chat/qwen3-coder-32k:latest
    auto-commits: false
  '';

  programs.gitui = {
    enable = true;
    theme = ''
      (
        selected_tab: Some(Reset),
        command_fg: Some(White),
        selection_bg: Some(Magenta),      # Changes the blue boxes to Magenta
        selection_fg: Some(White),        # Keeps the text white
        cmdbar_bg: Some(Rgb(20, 20, 20)), # Dark background for the bar
        cmdbar_extra_lines_bg: Some(Rgb(20, 20, 20)),
      )
    '';
  };

  programs.tmux = {
    enable = true;
    extraConfig = ''
      # --- THE FIX ---
      # Force tmux to start a non-login shell so it inherits your PATH
      set -g default-command "zsh"

      # Remove input lag (especially in Vim)
      set -s escape-time 0
      set -g mouse on
      set -g default-terminal "xterm-256color"
      set -ga terminal-overrides ",xterm-256color:Tc"
    '';
  };

  ### --- Shared Tool Configurations ---
  programs.starship.enable = true;

  # Global ripgrep configuration & ignore rules (used by rg and Telescope live_grep)
  xdg.configFile."ripgrep/ignore".text = ''
    target/
    node_modules/
    .bsp/
    .bloop/
    .metals/
    .sbt/
    *.class
    *.tasty
  '';

  xdg.configFile."ripgrep/config".text = ''
    --ignore-file=${config.home.homeDirectory}/.config/ripgrep/ignore
  '';

  ### 1. Generic Ghostty Dark Theme (Nightfly)
  xdg.configFile."ghostty/themes/dark".text = ''
    background = #011627
    foreground = #bdc1c6
    cursor-color = #82aaff
    cursor-text = #011627
    selection-background = #1d3b53
    selection-foreground = #bdc1c6

    # Normal ANSI colors (Nightfly)
    palette = 0=#1d3b53
    palette = 1=#fc514e
    palette = 2=#a1cd5e
    palette = 3=#e3d18a
    palette = 4=#82aaff
    palette = 5=#c792ea
    palette = 6=#7fdbca
    palette = 7=#a1aab8

    # Bright ANSI colors (Nightfly)
    palette = 8=#7c8f8f
    palette = 9=#ff5874
    palette = 10=#21c7a8
    palette = 11=#ecc48d
    palette = 12=#82aaff
    palette = 13=#ae81ff
    palette = 14=#7fdbca
    palette = 15=#d6deeb
  '';

  ### 2. Generic Ghostty Light Theme (Nightfox - Dayfox)
  xdg.configFile."ghostty/themes/light".text = ''
    background = #f6f2ee
    foreground = #3d2b5a
    cursor-color = #3d2b5a
    cursor-text = #f6f2ee
    selection-background = #e7d2be
    selection-foreground = #3d2b5a

    # Normal ANSI colors (Dayfox)
    palette = 0=#352c24
    palette = 1=#a5222f
    palette = 2=#396847
    palette = 3=#ac5402
    palette = 4=#2848a9
    palette = 5=#6e33ce
    palette = 6=#287980
    palette = 7=#f2e9e1

    # Bright ANSI colors (Dayfox)
    palette = 8=#534c45
    palette = 9=#b3434e
    palette = 10=#577f63
    palette = 11=#b86e28
    palette = 12=#4863b6
    palette = 13=#8452d5
    palette = 14=#488d93
    palette = 15=#f4ece6
  '';

  ### 3. Starship Dark Preset (Matching Nightfly)
  xdg.configFile."starship-dark.toml".text = ''
    palette = "nightfly"
    format = "$directory$git_branch$git_status$character"
    right_format = "$time"

    [palettes.nightfly]
    blue = "#82aaff"
    magenta = "#c792ea"
    cyan = "#7fdbca"
    green = "#a1cd5e"
    red = "#fc514e"
    yellow = "#ecc48d"

    [time]
    disabled = false
    time_format = "%R"
    style = "bold yellow"
  '';

  ### 4. Starship Light Preset (Matching Dayfox)
  xdg.configFile."starship-light.toml".text = ''
    palette = "dayfox"
    format = "$directory$git_branch$git_status$character"
    right_format = "$time"

    [palettes.dayfox]
    blue = "#2848a9"
    magenta = "#6e33ce"
    cyan = "#287980"
    green = "#396847"
    red = "#a5222f"
    yellow = "#ac5402"

    [time]
    disabled = false
    time_format = "%R"
    style = "bold yellow"
  '';

  xdg.configFile."ghostty/config".text = ''
    font-size = 14
    copy-on-select = clipboard
    config-file = ?active-theme
  '';

  programs.zoxide.enable = true;
  programs.fzf = {
    enable = true;
    historyWidget.zsh.command = "";
  };
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    config.global.log_format = "";
  };

  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
    flags = [ "--disable-up-arrow" ];
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # Runs BEFORE Home Manager initializes starship, zoxide, and atuin
    envExtra = ''
      if grep -q '"light"' "$HOME/.config/ghostty/active-theme" 2>/dev/null; then
        export STARSHIP_CONFIG="$HOME/.config/starship-light.toml"
        export BAT_THEME="GitHub"
      else
        export STARSHIP_CONFIG="$HOME/.config/starship-dark.toml"
        export BAT_THEME="GitHub"
      fi
    '';

    # Cache compinit dump for 24h so new tabs don't rescan all Nix store completions
    completionInit = ''
      autoload -Uz compinit
      if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
        compinit
      else
        compinit -C
      fi

      # -- setting ripgrep exclusions --
      export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/config"
    '';

    initContent = ''
      setopt IGNORE_EOF

      # The Fix for URLs: Stop Zsh from complaining about '?' or '&' in curls
      unsetopt nomatch

      # --- Terminal-Only Theme Switcher ---
      set_dark() {
        export STARSHIP_CONFIG="$HOME/.config/starship-dark.toml"
        export BAT_THEME="GitHub"
        export EZA_COLORS="di=1;34:ln=36:ex=32"
        mkdir -p "$HOME/.config/ghostty"
        echo 'theme = "dark"' > "$HOME/.config/ghostty/active-theme"
        osascript -e 'tell application "System Events" to tell process "Ghostty" to click menu item "Reload Configuration" of menu "Ghostty" of menu bar 1' >/dev/null 2>&1
      }

      set_light() {
        export STARSHIP_CONFIG="$HOME/.config/starship-light.toml"
        export BAT_THEME="GitHub"
        export EZA_COLORS="di=1;34:ln=36:ex=32"
        mkdir -p "$HOME/.config/ghostty"
        echo 'theme = "light"' > "$HOME/.config/ghostty/active-theme"
        osascript -e 'tell application "System Events" to tell process "Ghostty" to click menu item "Reload Configuration" of menu "Ghostty" of menu bar 1' >/dev/null 2>&1
      }

      # --- Custom Functions ---
      # 1. MacOS Clipboard
      ccat() { cat "$@" | pbcopy; echo "Copied to clipboard!"; }

      # 2. K8s context helpers
      mpd() { kubectx fxi-001-nonprod && kubens magicplus-dev; }

      #to prevent CTRL-D exiting Rex
      bindkey '^D' delete-char

    '';

    shellAliases = {
      # Pruned Git Set
      ggpush = "git push origin \"$(git rev-parse --abbrev-ref HEAD)\"";
      ggpull = "git pull origin \"$(git rev-parse --abbrev-ref HEAD)\"";
      gcam = "git commit -am";
      gco = "git checkout";
      gcb = "git checkout -b";
      gb = "git branch";
      gs = "git status";

      # Scripts & Tools
      cat = "bat -p";
      ll = "eza --all --long --group --group-directories-first --icons --header";
      vi = "nvim";
      vim = "nvim";
      gfl = "fshow";
      gfb = "fsb";
      gfs = "git fuzzy status";
      k = "kubectl ";
      tree = "tree -I 'node_modules|cache|target'";

      # MacOS Rebuild (Updated for Zsh)
      drsw = " sudo
        darwin-rebuild
        switch - -flake path:$HOME/nix/config#$(scutil --get LocalHostName)";
      colstart = "colima start --vm-type=vz --mount-type=virtiofs --vz-rosetta --cpu 6 --memory 8 --disk 100 --runtime docker";

    };
  };
}
