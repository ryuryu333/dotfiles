{ appConfigPath, ... }:
let
  appApi = import appConfigPath;
in
{
  imports = [
    appApi.nix-darwin
  ];
}
