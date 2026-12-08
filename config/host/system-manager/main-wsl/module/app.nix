{ appConfigPath, ... }:
let
  appApi = import appConfigPath;
in
{
  imports = [
    appApi.system-manager
  ];
}
