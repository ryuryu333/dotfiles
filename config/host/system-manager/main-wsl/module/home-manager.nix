{
  user,
  modulePaths,
  nix-versions,
  appArgs,
  ...
}:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = false;
    extraSpecialArgs = {
      inherit
        modulePaths
        nix-versions
        appArgs
        ;
    };
    users.${user} = {
      imports = [
        modulePaths.homeManager
        (modulePaths.homeManager + /wsl)
      ];
    };
  };
}
