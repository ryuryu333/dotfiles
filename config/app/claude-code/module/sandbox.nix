{
  programs.claude-code.settings.sandbox = {
    enabled = true;
    autoAllowBashIfSandboxed = true;
    allowUnsandboxedCommands = false;
    failIfUnavailable = true;
    network.deniedDomains = [ "*" ];
  };
}
