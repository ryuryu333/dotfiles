{ lib, pkgs }:
let
  seccompHelperLibraryPaths = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    "/usr/lib64"
    "/usr/lib/x86_64-linux-gnu"
  ];
in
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
      allowRead = seccompHelperLibraryPaths;
    };
    network = {
      deniedDomains = [ "*" ];
      allowManagedDomainsOnly = true;
      allowAllUnixSockets = false;
      allowLocalBinding = false;
    };
  };
}
