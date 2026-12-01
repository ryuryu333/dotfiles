{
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
      allowManagedReadPathsOnly = false;
    };
    network = {
      deniedDomains = [ "*" ];
      allowManagedDomainsOnly = true;
      allowAllUnixSockets = false;
      allowLocalBinding = false;
    };
  };
}
