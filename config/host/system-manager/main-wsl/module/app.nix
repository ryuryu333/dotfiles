{ lib, appConfigPath, ... }:
let
  appApi = import appConfigPath lib;
in
{
  imports = [
    appApi.system-manager
  ];
}
