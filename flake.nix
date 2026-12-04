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
          nixpkgs
          home-manager
          system-manager
          nix-darwin
          nix-homebrew
          nix-versions
          llm-agents
          ;
        module = dotfiles-private.homeManagerModules.git-email;
      };
    in
    {
      # WSL/Mac の環境構築用
      inherit (machineConfigOutputs)
        systemConfigs
        darwinConfigurations
        checks
        apps
        ;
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
        devShells = {
          config = pkgs.mkShell {
            packages = with pkgs; [
              go-task
              nickel
              nls
              gawk
              (bats.withLibraries (p: [
                p.bats-assert
                p.bats-support
              ]))
              jq
              nixfmt
              dotnet-sdk_10
            ];
          };
          infra = pkgs.mkShell {
            packages = with pkgs; [
              go-task
              nls
              nickel
              terraform
              google-cloud-sdk
              gh
            ];
            shellHook = ''
              export NICKEL_IMPORT_PATH="$PWD/infra/github"
            '';
          };
          telemetry =
            let
              claudeCode = self.exports.${system}.claude-code;
            in
            pkgs.mkShell {
              packages = with pkgs; [
                go-task
                bash
                curl
                jq
                nixfmt
              ];
              env.${claudeCode.mcpConfigVariable.name} = "${claudeCode.mcpConfigs.greptimedb-mcp-server}";
            };
          default = self.devShells.${system}.telemetry;
        };

        exports = (import ./config/app).flake-output pkgs;
      }
    );
}
