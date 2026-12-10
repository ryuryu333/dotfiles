let
  managedSettings = import ./module/managed-settings.nix;
in
{
  homeManagerCommon = {
    imports = [
      ./module/base.nix
      ./module/permissions.nix
      ./module/output-styles.nix
      ./module/skills.nix
      ./module/rules.nix
      ./module/process-wrapper.nix
    ];
  };

  homeManagerWsl = {
    imports = [
      ./module/telemetry.nix
    ];
  };

  systemManager = {
    imports = [
      managedSettings.system-manager
    ];
  };

  nixDarwin = {
    imports = [
      managedSettings.nix-darwin
    ];
  };

  flakeOutput =
    { pkgs }:
    {
      inherit (import ./process-wrapper { inherit pkgs; }) mcpConfigVariable;
      inherit (import ./mcp { inherit pkgs; }) mcpConfigs;
    };
}
