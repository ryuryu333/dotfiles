{
  config,
  lib,
  pkgs,
  ...
}:
let
  settings = {
    storage.data_home = "${config.xdg.dataHome}/greptimedb";
  };
in
{
  standaloneSettings = lib.pipe settings [

    ((pkgs.formats.toml { }).generate "standalone.toml")
  ];
}
