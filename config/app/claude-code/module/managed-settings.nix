let
  managedSettings =
    { lib, pkgs }:
    {
      strictPluginOnlyCustomization = [ "hooks" ];
      hooks = import ../hooks { inherit lib pkgs; };
      allowManagedHooksOnly = true;
      allowedMcpServers = [ ];
      allowManagedMcpServersOnly = true;
      disableRemoteControl = true;
      sandbox = {
        enabled = true;
        autoAllowBashIfSandboxed = true;
        allowUnsandboxedCommands = false;
        failIfUnavailable = true;
        enableWeakerNestedSandbox = false;
        enableWeakerNetworkIsolation = false;
        allowAppleEvents = false;
        allowNestedUserNamespaces = false;
        filesystem = {
          disabled = false;
          allowManagedReadPathsOnly = true;
        };
        network = {
          deniedDomains = [ "*" ];
          allowManagedDomainsOnly = true;
          allowAllUnixSockets = false;
          allowLocalBinding = false;
        };
      };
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
