{
  lib,
  callPackage,
  src,
}:
let
  package = callPackage ./package.nix { inherit src; };
in
{
  type = "stdio";
  command = lib.getExe package;
  args = [
    "--transport"
    "stdio"
    "--host"
    "127.0.0.1"
    "--port"
    "4002"
    "--http-protocol"
    "http"
    "--http-port"
    "4000"
    "--database"
    "claude_code"
    "--timezone"
    "Asia/Tokyo"
    "--allow-write"
    "false"
    "--mask-enabled"
    "true"
    "--audit-enabled"
    "true"
  ];
}
