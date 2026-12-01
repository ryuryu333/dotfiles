let
  managedSettings = import ./module/managed-settings.nix;
in
{
  home-manager-common = {
    imports = [
      ./module/base.nix
      ./module/permissions.nix
      ./module/output-styles.nix
      ./module/skills.nix
      ./module/rules.nix
    ];
  };

  home-manager-wsl = {
    imports = [
      ./module/telemetry.nix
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

  flake-output =
    { pkgs }:
    {
      mcpConfigs = (import ./mcp { inherit pkgs; }).mcpConfigs;
    };
}
