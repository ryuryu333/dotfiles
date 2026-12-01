{
  lib,
  callPackage,
  writeShellApplication,
  src,
}:
let
  greptimedb-mcp-server = callPackage ./package.nix { inherit src; };
in
writeShellApplication {
  name = "telemetry-mcp";
  text = ''
    exec ${lib.getExe greptimedb-mcp-server} \
      --transport stdio \
      --host 127.0.0.1 \
      --port 4002 \
      --http-protocol http \
      --http-port 4000 \
      --database claude_code \
      --timezone Asia/Tokyo \
      --allow-write false \
      --mask-enabled true \
      --audit-enabled true
  '';
}
