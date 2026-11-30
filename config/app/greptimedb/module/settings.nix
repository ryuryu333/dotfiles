{
  config,
  lib,
  pkgs,
  ...
}:
let
  settings = {
    storage.data_home = "${config.xdg.dataHome}/greptimedb";
    logging.enable_file_logging = false;
    enable_telemetry = false;
    default_timezone = "Asia/Tokyo";
    influxdb.enable = false;
    opentsdb.enable = false;
  };
in
{
  standaloneSettings = lib.pipe settings [

    ((pkgs.formats.toml { }).generate "standalone.toml")
  ];
}
