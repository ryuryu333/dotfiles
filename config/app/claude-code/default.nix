let
  sharedHomeManagerModules = [
    ./module/base.nix
    ./module/sandbox.nix
    ./module/permissions.nix
    ./module/output-styles.nix
    ./module/skills.nix
    ./module/rules.nix
  ];
in
{
  home-manager-wsl = {
    imports = sharedHomeManagerModules;
  };

  home-manager-mac = {
    imports = sharedHomeManagerModules ++ [
      ./module/hooks.nix
    ];
  };

  system-manager = {
    imports = [
      ./module/managed-settings.nix
    ];
  };
}
