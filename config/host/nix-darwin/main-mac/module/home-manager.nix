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
    useUserPackages = true;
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
        (modulePaths.homeManager + /mac)
      ];
    };
  };
}
