{
  description = "Dotfiles configuration";

  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
  };

  inputs = {
    dotfilesPrivate.url = "git+ssh://git@github.com/ryuryu333/dotfiles-private.git";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    flakeUtils.url = "github:numtide/flake-utils";
    homeManager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    systemManager = {
      url = "github:numtide/system-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixDarwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixHomebrew.url = "github:zhaofengli/nix-homebrew";
    llmAgents.url = "github:numtide/llm-agents.nix";
    nixVersions.url = "github:vic/nix-versions";
    gitHooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      dotfilesPrivate,
      nixpkgs,
      flakeUtils,
      homeManager,
      systemManager,
      nixDarwin,
      nixHomebrew,
      nixVersions,
      llmAgents,
      gitHooks,
    }:
    let
      supportSystems = with flakeUtils.lib.system; [
        x86_64-linux
        aarch64-darwin
      ];
      machineConfigOutputs = import ./config {
        inherit
          self
          homeManager
          systemManager
          nixDarwin
          nixHomebrew
          nixVersions
          llmAgents
          ;
        email = dotfilesPrivate.profile.email;
      };
    in
    {
      inherit (machineConfigOutputs)
        systemConfigs
        darwinConfigurations
        ;

      apps = import ./dev/app.nix { inherit nixpkgs systemManager nixDarwin; };

      checks = import ./dev/check.nix {
        inherit self;
        inherit (nixpkgs) lib;
      };
    }
    // flakeUtils.lib.eachSystem supportSystems (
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
        devShells = import ./dev {
          inherit
            self
            pkgs
            system
            gitHooks
            ;
        };

        exports = (import ./config/app nixpkgs.lib).flakeOutput pkgs;

        packages = (import ./config/app nixpkgs.lib).flakePackage pkgs;
      }
    );
}
