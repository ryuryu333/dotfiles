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
      ./module/process-wrapper.nix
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
      inherit (import ./process-wrapper { inherit pkgs; }) mcpConfigVariable;
      inherit (import ./mcp { inherit pkgs; }) mcpConfigs;
    };
}
