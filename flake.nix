{
  description = "MacOS Darwin Flake - Zsh Setup";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager }:
    let
      # Machine-specific values (hostname, username) kept out of git
      local = import ./local.nix;
    in
    {
      darwinConfigurations.${local.hostname} = nix-darwin.lib.darwinSystem {
        modules = [
          # System Level
          ({ pkgs, ... }: {
            services.tailscale.enable = true;
            services.karabiner-elements.enable = true;
            nix.enable = false;
            nixpkgs.config.allowUnfree = true;
            system.stateVersion = 6;
            nixpkgs.hostPlatform = "aarch64-darwin";

            environment.systemPackages = with pkgs; [
              firefox-bin
              brave
              raycast
              aerospace
            ];

            # Brave Browser Managed Policies (verify at brave://policy)
            # Note: uBlock Origin (MV2) is enabled separately at brave://settings/extensions/v2
            system.defaults.CustomSystemPreferences."com.brave.Browser" = {
              # AI & Content
              BraveAIChatEnabled = false; # Disables Leo AI assistant
              BraveNewsDisabled = true; # Disables Brave News feed
              BraveTalkDisabled = true; # Disables Brave Talk video calls

              # Crypto & Rewards
              BraveRewardsDisabled = true; # Disables Brave Rewards & BAT
              BraveWalletDisabled = true; # Disables built-in Crypto Wallet

              # VPN & Telemetry
              BraveVPNDisabled = true; # Disables Brave Firewall + VPN
              BraveP3AEnabled = false; # Disables Privacy-Preserving Product Analytics
              BraveStatsPingEnabled = false; # Disables daily usage ping
              BraveWebDiscoveryEnabled = false; # Disables Web Discovery Project

              # Password Manager & Tor
              PasswordManagerEnabled = false; # Disables built-in password manager (using Proton Pass)
              TorDisabled = true; # Disables Private Window with Tor

              # Force-installed Chrome Web Store Extensions
              # NOTE: uBlock Origin cannot be force-installed via policy (MV2).
              # After running drsw, enable it manually at: brave://settings/extensions/v2
              ExtensionInstallForcelist = [
                "ghmbeldphafepmbegfdlkpapadhbakde;https://clients2.google.com/service/update2/crx" # Proton Pass
                "dbepggeogbaibhgnhhndojpepiihcmeb;https://clients2.google.com/service/update2/crx" # Vimium
              ];
            };

            system.primaryUser = local.username;
            users.users.${local.username} = {
              name = local.username;
              home = "/Users/${local.username}";
            };
          })

          # Home Manager Level
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${local.username} = import ./home.nix;
            home-manager.backupFileExtension = "bak";
          }
        ];
      };
    };
}
