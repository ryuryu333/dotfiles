{
  user,
  appConfigPath,
  homeManagerModules,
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
        appConfigPath
        nix-versions
        appArgs
        ;
    };
    users.${user}.imports = homeManagerModules;
  };
}
