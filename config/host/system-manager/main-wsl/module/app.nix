{ modulePaths, ... }:
let
  appApi = import modulePaths.appConfig;
in
{
  imports = [
    appApi.system-manager
  ];
}
