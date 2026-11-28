{ ... }:
{
  imports = [
    ./module/nixconf.nix
    ./module/user.nix
    ./module/wslconf.nix
    ./module/home-manager.nix
    ./module/claude-code.nix
  ];
}
