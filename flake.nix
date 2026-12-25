{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    # nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    hyprland = {
      url = "github:hyprwm/Hyprland";
    };

    # hyprland-plugins = {
    #   url = "github:hyprwm/hyprland-plugins";
    # };

    # umbriel = {
    #   url = "github:noctalia-dev/umbriel";
    # };

    # herdr = {
    #   url = "github:ogulcancelik/herdr";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Do not make this follow nixpkgs: the CachyOS patches must match its pinned
    # kernel sources, and the binary cache is built from that pin.
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    # delta.url = "github:zed-industries/delta-nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      # nixpkgs-unstable,
      hyprland,
      # hyprland-plugins,
      # delta,
      # herdr,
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
          # ({ pkgs, ... }: {
          #   nixpkgs.overlays = [
          #     (final: prev: {
          #       # nixos-26.05 rusty-v8 fails `gn gen`; pull cached deno from unstable
          #       deno = nixpkgs-unstable.legacyPackages.${system}.deno;
          #     })
          #   ];
          # })
        ];
      };
      # compat alias for /etc/nixos#nixos
      nixosConfigurations.nixos = self.nixosConfigurations.oilrig;
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;
    };
}

