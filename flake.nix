{
  description = "Tom's NixOS Flake";

  inputs = {
    # Official NixOS package source, using nixos-unstable branch here
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Blender 5.2.3: keep Blender and its build dependencies fixed across updates.
    blender-nixpkgs.url = "github:NixOS/nixpkgs/d4f25a3e562008648d45bcf2d70bcc7422cad84e";

    # Yaak 2026.5.0 from https://github.com/NixOS/nixpkgs/pull/548416
    yaak-nixpkgs.url = "github:tomaisthorpe/nixpkgs/ddd5c5cafb088c48501336a6455ea29567e1fd81";

    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    # home-manager, used for managing user configuration
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };

    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    docker-tap = {
      url = "github:docker/homebrew-tap";
      flake = false;
    };

    hashicorp-tap = {
      url = "github:hashicorp/homebrew-tap";
      flake = false;
    };

    nikitabobko-tap = {
      url = "github:nikitabobko/homebrew-tap";
      flake = false;
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";

      # Optional but recommended to limit the size of your system closure.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    polybar-themes = {
      url = "github:adi1090x/polybar-themes";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      lanzaboote,
      nix-darwin,
      nix-homebrew,
      homebrew-core,
      homebrew-cask,
      docker-tap,
      hashicorp-tap,
      nikitabobko-tap,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      lib = nixpkgs.lib;
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      nixosConfigurations = {
        "laptop" = lib.nixosSystem {
          inherit system;

          specialArgs = inputs;
          modules = [
            ./hosts/laptop

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              home-manager.extraSpecialArgs = inputs // {
                isDesktop = false;
                isLinux = true;
              };
              home-manager.users.tom = import ./home;
              home-manager.backupFileExtension = "hm-backup";
            }
          ];
        };
        "desktop" = lib.nixosSystem {
          inherit system;

          specialArgs = inputs;
          modules = [
            lanzaboote.nixosModules.lanzaboote

            ./hosts/desktop

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              home-manager.extraSpecialArgs = inputs // {
                isDesktop = true;
                isLinux = true;
              };
              home-manager.users.tom = import ./home;
              home-manager.backupFileExtension = "hm-backup";
            }
          ];
        };
      };

      darwinConfigurations."MacBook-Pro-Tom-Aisthorpe" = nix-darwin.lib.darwinSystem {
        specialArgs = inputs;
        system = "aarch64-darwin";
        modules = [
           nix-homebrew.darwinModules.nix-homebrew
           {
             nix-homebrew = {
               enable = true;
               user = "tom";

               taps = {
                 "docker/homebrew-tap" = docker-tap;
                 "hashicorp/homebrew-tap" = hashicorp-tap;
                 "homebrew/homebrew-core" = homebrew-core;
                 "homebrew/homebrew-cask" = homebrew-cask;
                 "nikitabobko/homebrew-tap" = nikitabobko-tap;
               };

               mutableTaps = false;
             };
           }
           ./modules/homebrew.nix
          home-manager.darwinModules.home-manager
          {
            system.stateVersion = 6;
            system.primaryUser = "tom";
            
            # Disable nix-darwin's Nix management to work with Determinate
            nix.enable = false;
            
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            home-manager.extraSpecialArgs = inputs // {
              isDesktop = false;
              isLinux = false;
            };
            home-manager.users.tom = import ./home;
          }
          
          { nix.settings.trusted-users = ["root" "tom"]; }
          # Allow unfree packages
          { nixpkgs.config.allowUnfree = true; }
        ];
      };
    };
}
