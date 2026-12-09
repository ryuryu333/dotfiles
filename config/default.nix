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
  pc = import ./pc.nix;
  appArgs = {
    inherit llm-agents email;
    wsl = {
      inherit (pc.wsl) dotfilesAbsolutePath;
    };
  };
  homeManagerArgs = {
    inherit appArgs appConfigPath nix-versions;
  };
in
{
  systemConfigs = {
    "${pc.wsl.hostname}" = system-manager.lib.makeSystemConfig {
      specialArgs = {
        inherit (pc.wsl)
          user
          hostPlatform
          home
          ;
        inherit appConfigPath homeManagerArgs;
        homeManagerModules = [
          ./user/home-manager
          ./user/home-manager/wsl
        ];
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
          homeManagerArgs
          ;
        inherit (pc.mac) user hostPlatform home;
        homeManagerModules = [
          ./user/home-manager
          ./user/home-manager/mac
        ];
      };
      modules = [
        ./host/nix-darwin/main-mac
        home-manager.darwinModules.home-manager
        nix-homebrew.darwinModules.nix-homebrew
      ];
    };
  };
}
