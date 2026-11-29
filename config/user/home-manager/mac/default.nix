{ modulePaths, ... }:
let
  appApi = import modulePaths.appConfig;
in
{
  imports = [
    appApi.home-manager-mac
  ];
}
