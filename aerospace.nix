{ ... }:
{
  xdg.configFile."aerospace/aerospace.toml".text = ''
    start-at-login = true
    after-login-command = []
    after-startup-command = []

    enable-normalization-flatten-containers = true
    enable-normalization-opposite-orientation-for-nested-containers = true

    accordion-padding = 30
    default-root-container-layout = 'tiles'
    default-root-container-orientation = 'auto'

    [gaps]
    inner.horizontal = 8
    inner.vertical = 8
    outer.left = 8
    outer.bottom = 8
    outer.top = 8
    outer.right = 8

    [mode.main.binding]
    # --- Focus Navigation (Caps Lock + HJKL) ---
    cmd-alt-ctrl-h = 'focus left'
    cmd-alt-ctrl-j = 'focus down'
    cmd-alt-ctrl-k = 'focus up'
    cmd-alt-ctrl-l = 'focus right'

    # --- Move Windows within Workspace (Caps Lock + Shift + HJKL) ---
    cmd-alt-shift-ctrl-h = 'move left'
    cmd-alt-shift-ctrl-j = 'move down'
    cmd-alt-shift-ctrl-k = 'move up'
    cmd-alt-shift-ctrl-l = 'move right'

    # --- Join Windows into Split Containers (Caps Lock + Arrow Keys) ---
    cmd-alt-ctrl-left = 'join-with left'
    cmd-alt-ctrl-down = 'join-with down'
    cmd-alt-ctrl-up = 'join-with up'
    cmd-alt-ctrl-right = 'join-with right'

    # --- Resize Windows (Caps Lock + - / =) & Balance (Caps Lock + 0) ---
    cmd-alt-ctrl-minus = 'resize smart -50'
    cmd-alt-ctrl-equal = 'resize smart +50'
    cmd-alt-ctrl-0 = 'balance-sizes'

    # --- Named Workspaces (Caps Lock + B/C/T/M) ---
    cmd-alt-ctrl-b = 'workspace browser'
    cmd-alt-ctrl-c = 'workspace coding'
    cmd-alt-ctrl-t = 'workspace terminal'
    cmd-alt-ctrl-m = 'workspace messaging'

    # --- Move Window to Named Workspaces ---
    cmd-alt-shift-ctrl-b = 'move-node-to-workspace browser'
    cmd-alt-shift-ctrl-c = 'move-node-to-workspace coding'
    cmd-alt-shift-ctrl-t = 'move-node-to-workspace terminal'
    cmd-alt-shift-ctrl-m = 'move-node-to-workspace messaging'

    # --- Workspaces 1-9 (Caps Lock + 1-9) ---
    cmd-alt-ctrl-1 = 'workspace 1'
    cmd-alt-ctrl-2 = 'workspace 2'
    cmd-alt-ctrl-3 = 'workspace 3'
    cmd-alt-ctrl-4 = 'workspace 4'
    cmd-alt-ctrl-5 = 'workspace 5'
    cmd-alt-ctrl-6 = 'workspace 6'
    cmd-alt-ctrl-7 = 'workspace 7'
    cmd-alt-ctrl-8 = 'workspace 8'
    cmd-alt-ctrl-9 = 'workspace 9'

    # --- Move Window to Workspace 1-9 (Caps Lock + Shift + 1-9) ---
    cmd-alt-shift-ctrl-1 = 'move-node-to-workspace 1'
    cmd-alt-shift-ctrl-2 = 'move-node-to-workspace 2'
    cmd-alt-shift-ctrl-3 = 'move-node-to-workspace 3'
    cmd-alt-shift-ctrl-4 = 'move-node-to-workspace 4'
    cmd-alt-shift-ctrl-5 = 'move-node-to-workspace 5'
    cmd-alt-shift-ctrl-6 = 'move-node-to-workspace 6'
    cmd-alt-shift-ctrl-7 = 'move-node-to-workspace 7'
    cmd-alt-shift-ctrl-8 = 'move-node-to-workspace 8'
    cmd-alt-shift-ctrl-9 = 'move-node-to-workspace 9'

    # --- Layout & Window State ---
    cmd-alt-shift-ctrl-a = 'fullscreen'                                # Toggle fullscreen
    cmd-alt-shift-ctrl-f = 'layout floating tiling'                    # Toggle floating vs. tiled
    cmd-alt-ctrl-slash = 'layout tiles horizontal vertical'            # Flip split direction
    cmd-alt-ctrl-comma = 'layout accordion horizontal vertical'        # Toggle accordion layout
    cmd-alt-ctrl-tab = 'workspace-back-and-forth'                      # Jump to previous workspace

    # --- Terminal (Ghostty) ---
    cmd-alt-ctrl-enter = 'exec-and-forget open -na Ghostty'            # Open new Ghostty window
    cmd-9 = 'exec-and-forget open -a Ghostty'                          # Focus existing Ghostty

    # --- Raycast ---
    cmd-alt-ctrl-d = 'exec-and-forget open "raycast://"'                                                      # App launcher
    cmd-alt-ctrl-w = 'exec-and-forget open "raycast://extensions/raycast/navigation/switch-windows"'         # Window switcher
    cmd-alt-ctrl-f = 'exec-and-forget open "raycast://extensions/raycast/file-search/search-files"'           # File search
    cmd-alt-ctrl-v = 'exec-and-forget open "raycast://extensions/raycast/clipboard-history/clipboard-history"' # Clipboard history

    # --- Vaste Workspaces voor Apps ---
    [[on-window-detected]]
    if.app-id = 'org.mozilla.firefox'
    run = 'move-node-to-workspace browser'

    [[on-window-detected]]
    if.app-id = 'com.jetbrains.intellij'
    run = 'move-node-to-workspace coding'

    [[on-window-detected]]
    if.app-id = 'com.microsoft.teams2'
    run = 'move-node-to-workspace messaging'

    [[on-window-detected]]
    if.app-id = 'com.microsoft.Outlook'
    run = 'move-node-to-workspace 5'

    # --- Floating Rules voor Modals & Non-Tiling Apps ---
    [[on-window-detected]]
    if.app-id = 'com.tinyspeck.slackmacgap'
    run = 'layout floating'

    [[on-window-detected]]
    if.app-id = 'com.spotify.client'
    run = 'layout floating'

    [[on-window-detected]]
    if.app-id = 'us.zoom.xos'
    run = 'layout floating'

    [[on-window-detected]]
    if.app-id = 'com.apple.finder'
    run = 'layout floating'
  '';
}
