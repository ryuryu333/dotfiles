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
  modulePaths = {
    appConfig = ./app;
    homeManager = ./user/home-manager;
  };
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
          dotfilesAbsolutePath
          ;
        inherit
          modulePaths
          nix-versions
          llm-agents
          email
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
          modulePaths
          nix-versions
          llm-agents
          email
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
