{ ... }:
{
  imports = [
    ./module/nixpkgs.nix
    ./module/user.nix
    ./module/wslconf.nix
    ./module/home-manager.nix
    ./module/app.nix
  ];
}
