{ appConfigPath, ... }:
let
  appApi = import appConfigPath;
in
{
  imports = [
    appApi.home-manager-mac
  ];
}
