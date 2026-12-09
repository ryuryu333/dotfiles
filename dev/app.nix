{
  nixpkgs,
  system-manager,
  nix-darwin,
}:
{
  x86_64-linux.system-manager = {
    type = "app";
    program = nixpkgs.lib.pipe system-manager [
      (attrs: attrs.packages.x86_64-linux.default)
      (package: nixpkgs.lib.getExe' package "system-manager")
    ];
  };

  aarch64-darwin.darwin-rebuild = {
    type = "app";
    program = nixpkgs.lib.pipe nix-darwin [
      (attrs: attrs.packages.aarch64-darwin.darwin-rebuild)
      (package: nixpkgs.lib.getExe' package "darwin-rebuild")
    ];
  };
}
