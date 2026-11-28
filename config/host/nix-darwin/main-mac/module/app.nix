{ modulePaths, ... }:
let
  appApi = import modulePaths.appConfig;
in
{
  imports = [
    appApi.nix-darwin
  ];
}
