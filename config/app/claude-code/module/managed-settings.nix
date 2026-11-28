let
  managedSettings =
    { lib, pkgs }:
    {
      strictPluginOnlyCustomization = [ "hooks" ];
      hooks = import ../hooks { inherit lib pkgs; };
      allowedMcpServers = [ ];
      allowManagedMcpServersOnly = true;
      disableRemoteControl = true;
      sandbox.filesystem.allowManagedReadPathsOnly = true;
      sandbox.network.allowManagedDomainsOnly = true;
    };
in
{
  system-manager =
    { lib, pkgs, ... }:
    {
      environment.etc."claude-code/managed-settings.json".text = builtins.toJSON (
        managedSettings { inherit lib pkgs; }
      );
    };

  nix-darwin =
    { lib, pkgs, ... }:
    {
      environment.etc."claude-code/managed-settings.json".text = builtins.toJSON (
        managedSettings { inherit lib pkgs; }
      );

      system.activationScripts.postActivation.text =
        let
          linkDirectory = "/Library/Application Support/ClaudeCode";
          linkPath = "${linkDirectory}/managed-settings.json";
        in
        ''
          mkdir -p ${lib.escapeShellArg linkDirectory}
          ln -sf /etc/claude-code/managed-settings.json ${lib.escapeShellArg linkPath}
        '';
    };
}
