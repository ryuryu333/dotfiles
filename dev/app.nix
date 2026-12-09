{
  nixpkgs,
  system-manager,
  nix-darwin,
}:
{
  x86_64-linux.system_manager =
    let
      sm_pkg = system-manager.packages.x86_64-linux.default;
      sm_bin = nixpkgs.lib.getExe' sm_pkg "system-manager";
    in
    {
      type = "app";
      program = sm_bin;
    };

  aarch64-darwin.darwin-rebuild = {
    type = "app";
    program = nixpkgs.lib.getExe' nix-darwin.packages.aarch64-darwin.darwin-rebuild "darwin-rebuild";
  };
}
