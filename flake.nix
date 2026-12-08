{
  description = "Dotfiles configuration";

  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
  };

  inputs = {
    dotfiles-private.url = "git+ssh://git@github.com/ryuryu333/dotfiles-private.git";
    # nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-26.11";
    flake-utils.url = "github:numtide/flake-utils";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    system-manager = {
      url = "github:numtide/system-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    llm-agents.url = "github:numtide/llm-agents.nix";
    nix-versions.url = "github:vic/nix-versions";
  };

  outputs =
    {
      self,
      dotfiles-private,
      nixpkgs,
      flake-utils,
      home-manager,
      system-manager,
      nix-darwin,
      nix-homebrew,
      nix-versions,
      llm-agents,
    }:
    let
      supportSystems = with flake-utils.lib.system; [
        x86_64-linux
        aarch64-darwin
      ];
      machineConfigOutputs = import ./config {
        inherit
          self
          home-manager
          system-manager
          nix-darwin
          nix-homebrew
          nix-versions
          llm-agents
          ;
        email = dotfiles-private.profile.email;
      };
    in
    {
      # WSL/Mac の環境構築用
      inherit (machineConfigOutputs)
        systemConfigs
        darwinConfigurations
        ;

      apps = import ./dev/app.nix { inherit nixpkgs system-manager; };

      checks = import ./dev/check.nix {
        inherit self;
        inherit (nixpkgs) lib;
      };
    }
    # terraform の編集・実行用の環境など
    // flake-utils.lib.eachSystem supportSystems (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfreePredicate =
            pkg:
            builtins.elem (pkgs.lib.getName pkg) [
              "terraform"
            ];
        };
      in
      {
        devShells = import ./dev { inherit self pkgs system; };

        exports = (import ./config/app).flake-output pkgs;
      }
    );
}
