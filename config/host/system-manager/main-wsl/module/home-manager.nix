{
  user,
  homeManagerModules,
  homeManagerArgs,
  ...
}:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = false;
    extraSpecialArgs = homeManagerArgs;
    users.${user}.imports = homeManagerModules;
  };
}
