{
  system-manager = {
    environment.etc."nix/nix.custom.conf".text = builtins.readFile ./wsl/custom.conf;
  };
}
