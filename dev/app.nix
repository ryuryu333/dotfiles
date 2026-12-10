{
  nixpkgs,
  systemManager,
  nixDarwin,
}:
{
  x86_64-linux.system-manager = {
    type = "app";
    program = nixpkgs.lib.pipe systemManager [
      (attrs: attrs.packages.x86_64-linux.default)
      (package: nixpkgs.lib.getExe' package "system-manager")
    ];
    meta.description = "Manage system configurations using Nix on any Linux distribution";
  };

  aarch64-darwin.darwin-rebuild = {
    type = "app";
    program = nixpkgs.lib.pipe nixDarwin [
      (attrs: attrs.packages.aarch64-darwin.darwin-rebuild)
      (package: nixpkgs.lib.getExe' package "darwin-rebuild")
    ];
    meta.description = "Build and apply nix-darwin system configurations";
  };
}
