{
  inputs = {
    slippi = {
      url = "github:lytedev/slippi-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    #openmw-nix.url = "git+https://codeberg.org/PopeRigby/openmw-nix.git";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    helium-browser = {
      url = "github:adam-tj/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    # duckstation-appimage = {
    #   url = "github:adam-tj/duckstation-appimage";
    # };
    wg-easy.url = "github:adam-tj/wg-easy-nix";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager-stable = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    akizip = {
      url = "github:adam-tj/akizip-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nixos-update-checker = {
      url = "github:adam-tj/nixos-update-checker/latest";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nix-craftapps = {
      url = "github:olafkfreund/nix-craftapps";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    #sam-repo.url = "github:adam-tj/nixpkgs/steam-art-manager";
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-unstable,
      nixos-hardware,
      home-manager,
      slippi,
      #openmw-nix,
      sops-nix,
      helium-browser,
      # duckstation-appimage,
      wg-easy,
      akizip,
      nixos-update-checker,
      nix-craftapps,
      ...
    }@inputs:
    let
      # 1. MOVE THIS TO THE TOP SO EVERYTHING BELOW CAN USE IT
      insecurePackagesList = import ./modules/common/whitelist-insecure-packages.nix;

      # svpOverlay = final: prev: {
      #   svp-with-mpv = final.callPackage ./nix-overlays/svp-with-mpv/package.nix { };
      # };
      bgrtOverlay = final: prev: {
        nixos-bgrt-plymouth-no-firmware =
          final.callPackage ./nix-overlays/nixos-bgrt-plymouth-no-firmware/package.nix
            { };
      };

      mpvVsOverlay =
        final: prev:
        let
          vsWithPlugins = final.vapoursynth.withPlugins [
            final.vapoursynth-mvtools
          ];
          openclLibPath = "${vsWithPlugins}/lib:${final.ocl-icd}/lib:${final.rocmPackages.clr}/lib";
          openclVendors = "${final.rocmPackages.clr.icd}/etc/OpenCL/vendors";
        in
        {
          mpv-unwrapped = prev.mpv-unwrapped.override {
            vapoursynthSupport = true;
            vapoursynth = vsWithPlugins;
          };

          mpv = prev.mpv.override {
            extraMakeWrapperArgs = [
              "--prefix"
              "LD_LIBRARY_PATH"
              ":"
              openclLibPath
              "--set"
              "OCL_ICD_VENDORS"
              openclVendors
            ];
          };

          jellyfin-desktop = prev.jellyfin-desktop.overrideAttrs (oldAttrs: {
            qtWrapperArgs = (oldAttrs.qtWrapperArgs or [ ]) ++ [
              "--prefix"
              "PYTHONPATH"
              ":"
              "${vsWithPlugins}/lib/python${final.python3.pythonVersion}/site-packages"
              "--prefix"
              "LD_LIBRARY_PATH"
              ":"
              openclLibPath
              "--set"
              "OCL_ICD_VENDORS"
              openclVendors
            ];
          });

          celluloid = prev.celluloid.overrideAttrs (oldAttrs: {
            nativeBuildInputs = (oldAttrs.nativeBuildInputs or [ ]) ++ [ final.makeBinaryWrapper ];
            postInstall = (oldAttrs.postInstall or "") + ''
              wrapProgram $out/bin/celluloid \
                --prefix PYTHONPATH : "${vsWithPlugins}/${final.python3.sitePackages}" \
                --prefix LD_LIBRARY_PATH : "${openclLibPath}" \
                --set OCL_ICD_VENDORS "${openclVendors}" \
                --prefix LIBGL_DRIVERS_PATH : "/run/opengl-driver/lib/dri"
            '';
          });

          jellyfin-mpv-shim = prev.jellyfin-mpv-shim.overrideAttrs (oldAttrs: {
            makeWrapperArgs = (oldAttrs.makeWrapperArgs or [ ]) ++ [
              "--prefix"
              "PYTHONPATH"
              ":"
              "${vsWithPlugins}/${final.python3.sitePackages}"
              "--prefix"
              "LD_LIBRARY_PATH"
              ":"
              openclLibPath
              "--set"
              "OCL_ICD_VENDORS"
              openclVendors
            ];
          });

          pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
            (pyFinal: pyPrev: {
              python-mpv-jsonipc = pyPrev.python-mpv-jsonipc.overridePythonAttrs {
                doCheck = false;
              };
            })
          ];

        };

      pkgsWithMpvVs = import nixpkgs-unstable {
        system = "x86_64-linux";
        config.allowUnfree = true;
        #config.permittedInsecurePackages = insecurePackagesList;
        overlays = [ mpvVsOverlay ];
      };

      pkgsWithBgrt = import nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
        #config.permittedInsecurePackages = insecurePackagesList;
        overlays = [ bgrtOverlay ];
      };

      pkgsUnstable = import nixpkgs-unstable {
        system = "x86_64-linux";
        config.allowUnfree = true;
        config.permittedInsecurePackages = insecurePackagesList;
      };

      commonModules = [
        home-manager.nixosModules.home-manager
      ];
    in
    {
      nixosConfigurations = {
        # Laptop Configuration
        thinkpad = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit
              inputs
              pkgsUnstable
              pkgsWithBgrt
              pkgsWithMpvVs
              ;
          };
          modules = commonModules ++ [
            ./hosts/thinkpad.nix
            nixos-hardware.nixosModules.lenovo-thinkpad-l13
            {
              #nixpkgs.overlays = [ openldapOverlay ];
              nixpkgs.config.permittedInsecurePackages = insecurePackagesList;
            }
            {
              home-manager = {
                useGlobalPkgs = false;
                useUserPackages = true;
                backupFileExtension = "backup";
                users.adam = ./modules/thinkpad/home.nix;
                sharedModules = [
                  {
                    nixpkgs.overlays = [
                      mpvVsOverlay
                    ];
                    nixpkgs.config.allowUnfree = true;
                    #nixpkgs.config.permittedInsecurePackages = insecurePackagesList;
                  }
                ];
                extraSpecialArgs = {
                  inherit inputs pkgsWithMpvVs;
                  pkgs-unstable = pkgsUnstable; # Use the fixed instance
                };
              };
            }
          ];
        };
        # Server Configuration
        server = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit
              inputs
              ;
          };
          modules = [
            inputs.home-manager-stable.nixosModules.home-manager
            ./hosts/server.nix
            sops-nix.nixosModules.sops
            wg-easy.nixosModules.wg-easy
            {
              nixpkgs.config.permittedInsecurePackages = insecurePackagesList;
            }
            {
              home-manager = {
                useGlobalPkgs = false;
                useUserPackages = true;
                backupFileExtension = "backup";
                users.adam = ./modules/server/home.nix;
                sharedModules = [
                  {
                    nixpkgs.config.allowUnfree = true;
                    #nixpkgs.config.permittedInsecurePackages = insecurePackagesList;
                  }
                ];
              };
            }
          ];
        };
        # Desktop Configuration
        desktop = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit
              inputs
              pkgsUnstable
              pkgsWithMpvVs;
            #openmwPkgs = openmw-nix.packages.x86_64-linux;
          };
          modules = commonModules ++ [
            ./hosts/desktop.nix
            sops-nix.nixosModules.sops
            {
              nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
              nixpkgs.config.permittedInsecurePackages = insecurePackagesList;
            }
            {
              home-manager = {
                useGlobalPkgs = false;
                useUserPackages = true;
                backupFileExtension = "backup";
                users.adam = ./modules/desktop/home.nix;
                sharedModules = [
                  {
                    nixpkgs.overlays = [
                      mpvVsOverlay
                    ];
                    nixpkgs.config.allowUnfree = true;
                    #nixpkgs.config.permittedInsecurePackages = insecurePackagesList;
                  }
                ];
                extraSpecialArgs = {
                  inherit inputs pkgsWithMpvVs;
                  pkgs-unstable = pkgsUnstable; # Use the fixed instance
                };
              };
            }
          ];
        };
      };
    };
}
