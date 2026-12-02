darwin-nix Setup
================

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

3. Apply the configuration:
   sudo darwin-rebuild switch --flake path:$HOME/nix/config#$(scutil --get LocalHostName)

   After the first successful switch, you can use the `drsw` alias.