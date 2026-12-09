{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    hyprland = {
		url = "github:hyprwm/Hyprland";
	};

    hyprland-plugins = {
      url = "github:hyprwm/hyprland-plugins";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };

	# umbriel = {
	#   url = "github:noctalia-dev/umbriel";
	# };

	# herdr = {
    #   url = "github:ogulcancelik/herdr";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    quickshell = {
      url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
    };
    tg = {
      url = "git+https://tangled.org/aly.codes/tg";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
    };

	# delta.url = "github:zed-industries/delta-nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      hyprland,
      hyprland-plugins,
      noctalia,
	  # delta,
      # herdr,
      quickshell,
      tg,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.oilrig = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          inputs.lanzaboote.nixosModules.lanzaboote
          ./hosts/oilrig
          ({ pkgs, ... }: {
            nixpkgs.overlays = [
              (final: prev: {
                # nixos-26.05 rusty-v8 fails `gn gen`; pull cached deno from unstable
                deno = nixpkgs-unstable.legacyPackages.${system}.deno;
              })
            ];
          })
        ];
      };
      # compat alias for /etc/nixos#nixos
      nixosConfigurations.nixos = self.nixosConfigurations.oilrig;
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;
    };
}

