outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager }:
    let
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
              raycast
              aerospace
            ];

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