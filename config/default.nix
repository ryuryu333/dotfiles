{
  self,
  homeManager,
  systemManager,
  nixDarwin,
  nixHomebrew,
  nixVersions,
  llmAgents,
  email,
}:
let
  appConfigPath = ./app;
  pc = import ./pc.nix;
  appArgs = {
    inherit llmAgents email;
    wsl = {
      inherit (pc.wsl) dotfilesAbsolutePath;
    };
  };
  homeManagerArgs = {
    inherit appArgs appConfigPath nixVersions;
  };
in
{
  systemConfigs = {
    "${pc.wsl.hostname}" = systemManager.lib.makeSystemConfig {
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
        homeManager.nixosModules.home-manager
      ];
    };
  };

  darwinConfigurations = {
    "${pc.mac.hostname}" = nixDarwin.lib.darwinSystem {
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
        homeManager.darwinModules.home-manager
        nixHomebrew.darwinModules.nix-homebrew
      ];
    };
  };
}
