{
  self,
  home-manager,
  system-manager,
  nix-darwin,
  nix-homebrew,
  nix-versions,
  llm-agents,
  email,
}:
let
  appConfigPath = ./app;
  homeManagerConfigPath = ./user/home-manager;
  pc = import ./pc.nix;
  appArgs = {
    inherit llm-agents email;
    wsl = {
      inherit (pc.wsl) dotfilesAbsolutePath;
    };
  };
in
{
  systemConfigs = {
    main_wsl = system-manager.lib.makeSystemConfig {
      specialArgs = {
        inherit (pc.wsl)
          user
          hostPlatform
          home
          ;
        inherit
          appConfigPath
          homeManagerConfigPath
          nix-versions
          appArgs
          ;
      };
      modules = [
        ./host/system-manager/main-wsl
        home-manager.nixosModules.home-manager
      ];
    };
  };

  darwinConfigurations = {
    "${pc.mac.hostname}" = nix-darwin.lib.darwinSystem {
      specialArgs = {
        inherit
          self
          appConfigPath
          homeManagerConfigPath
          nix-versions
          appArgs
          ;
        inherit (pc.mac) user hostPlatform home;
      };
      modules = [
        ./host/nix-darwin/main-mac
        home-manager.darwinModules.home-manager
        nix-homebrew.darwinModules.nix-homebrew
      ];
    };
  };
}
