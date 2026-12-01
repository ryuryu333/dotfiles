{ pkgs, ... }:
let
  processWrapper = import ../process-wrapper { inherit pkgs; };
in
{
  home.packages = [
    processWrapper.package
  ];
}
