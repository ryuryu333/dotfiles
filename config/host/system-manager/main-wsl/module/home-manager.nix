{
  user,
  home,
  dotfilesAbsolutePath,
  modulePaths,
  nix-versions,
  llm-agents,
  email,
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
        llm-agents
        email
        user
        home
        dotfilesAbsolutePath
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
