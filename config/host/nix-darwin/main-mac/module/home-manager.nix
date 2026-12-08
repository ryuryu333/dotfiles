{
  user,
  home,
  modulePaths,
  nix-versions,
  llm-agents,
  email,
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
