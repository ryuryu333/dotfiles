{
  user,
  homeManagerModules,
  homeManagerArgs,
  ...
}:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = homeManagerArgs;
    users.${user}.imports = homeManagerModules;
  };
}
