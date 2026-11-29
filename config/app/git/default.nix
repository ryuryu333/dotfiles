{
  home-manager-common =
    { modulePaths, ... }:
    {
      imports = [
        ./base.nix
        modulePaths.gitEmail
      ];
    };
}
