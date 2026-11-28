let
  managedSettings = import ./module/managed-settings.nix;
in
{
  home-manager-common = {
    imports = [
      ./module/base.nix
      ./module/sandbox.nix
      ./module/permissions.nix
      ./module/output-styles.nix
      ./module/skills.nix
      ./module/rules.nix
    ];
  };

  system-manager = {
    imports = [
      managedSettings.system-manager
    ];
  };

  nix-darwin = {
    imports = [
      managedSettings.nix-darwin
    ];
  };
}
