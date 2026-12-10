{ lib, ... }:
let
  settings = {
    trusted-substituters = [
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  toConfValue = values: lib.concatStringsSep " " values;
  toConfLine = lib.generators.mkKeyValueDefault { mkValueString = toConfValue; } " = ";
  customConf = lib.generators.toKeyValue { mkKeyValue = toConfLine; } settings;
in
{
  environment.etc."nix/nix.custom.conf".text = customConf;
}
