{
  user,
  home,
  modulePaths,
  nix-versions,
  llm-agents,
  email,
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
        llm-agents
        email
        user
        home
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
