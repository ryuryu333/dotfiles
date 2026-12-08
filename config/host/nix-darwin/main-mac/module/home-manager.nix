{
  user,
  appConfigPath,
  homeManagerConfigPath,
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
        appConfigPath
        nix-versions
        appArgs
        ;
    };
    users.${user} = {
      imports = [
        homeManagerConfigPath
        (homeManagerConfigPath + /mac)
      ];
    };
  };
}
