{
  self,
  nixpkgs,
  home-manager,
  system-manager,
  nix-darwin,
  nix-homebrew,
  nix-versions,
  llm-agents,
  email,
}:
let
  modulePaths = {
    appConfig = ./app;
    homeManager = ./user/home-manager;
  };
  my_pc = import ./pc.nix;
in
{
  systemConfigs = {
    main_wsl = system-manager.lib.makeSystemConfig {
      specialArgs = {
        inherit (my_pc.wsl)
          user
          hostPlatform
          home
          dotfiles
          ;
        inherit
          modulePaths
          nix-versions
          llm-agents
          email
          ;
      };
      modules = [
        ./host/system-manager/main-wsl
        home-manager.nixosModules.home-manager
      ];
    };
  };

  darwinConfigurations = {
    "${my_pc.mac.hostname}" = nix-darwin.lib.darwinSystem {
      specialArgs = {
        inherit
          self
          modulePaths
          nix-versions
          llm-agents
          email
          ;
        inherit (my_pc.mac) user hostPlatform home;
      };
      modules = [
        ./host/nix-darwin/main-mac
        home-manager.darwinModules.home-manager
        nix-homebrew.darwinModules.nix-homebrew
      ];
    };
  };

  checks = {
    x86_64-linux.wsl = self.systemConfigs.main_wsl;
    aarch64-darwin.mac = self.darwinConfigurations.${my_pc.mac.hostname}.system;
  };

  apps = {
    x86_64-linux.system_manager =
      let
        sm_pkg = system-manager.packages.x86_64-linux.default;
        sm_bin = nixpkgs.lib.getExe' sm_pkg "system-manager";
      in
      {
        type = "app";
        program = sm_bin;
      };
  };
}
