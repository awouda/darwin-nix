darwin-nix Setup
================


## Manual App Installs (`.dmg`)

Install the following apps directly via their `.dmg` installers instead of Nix:

- **Brave / Firefox:** Keeps built-in security auto-updaters working (since `/nix/store` is read-only).
- **IntelliJ IDEA** Keeps built-in security auto-updaters working
- **Tinycast:** Prevents macOS from resetting Accessibility permissions every time the `/nix/store` path changes on a Nix update.
- **Ghostty:** Same, auto-updater keeps working


0. Install Nix (Determinate Systems):
   curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
   (Alternatively, download and run the macOS .pkg from https://determinate.systems)

   Restart your terminal after installation.

1. Clone this repository into ~/nix/config:
   git clone https://github.com/awouda/darwin-nix.git ~/nix/config
   cd ~/nix/config

2. Create local.nix (this file is gitignored and stays on this machine):
   cat << 'EOF' > local.nix
   {
     hostname = "<NEW-HOSTNAME>";
     username = "<NEW-USERNAME>";
   }
   EOF

   Replace the placeholders with your machine's actual values:
   - <NEW-HOSTNAME>: run `scutil --get LocalHostName`
   - <NEW-USERNAME>: run `whoami`

3. Bootstrap nix-darwin (first-time run):
   sudo nix run nix-darwin -- switch --flake path:$HOME/nix/config#$(scutil --get LocalHostName)

   After the first successful switch, use the `drsw` alias for updates.

4. Post-install manual steps:
   - Brave: Open brave://settings/extensions/v2 and toggle uBlock Origin On.
   - Hyperkey: Enable Hyper Key in Tinycast Settings -> General -> Hyper Key (without Shift)
   - add Tynicast settings for: hyper+w  for window selector, hyper+d for general app selector, hyper+f for file search

Make a symlink for ideavimrc

`ln -s "$HOME/nix/config/.ideavimrc" "$HOME/.ideavimrc"`
