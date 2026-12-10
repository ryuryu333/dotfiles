let
  managedSettings = import ../managed-settings;
in
{
  systemManager =
    { lib, pkgs, ... }:
    {
      environment.etc."claude-code/managed-settings.json".text = builtins.toJSON (managedSettings {
        inherit lib pkgs;
      });
    };

  nixDarwin =
    { lib, pkgs, ... }:
    {
      environment.etc."claude-code/managed-settings.json".text = builtins.toJSON (managedSettings {
        inherit lib pkgs;
      });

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
