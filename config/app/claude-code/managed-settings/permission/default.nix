{ lib, pkgs }:
let
  enforcementSettings = import ./enforcement.nix;

  webfetchAllowRules = lib.pipe ./allow-webfetch.nix [
    (path: import path { inherit lib; })
    (attrs: attrs.domains)
    (map (domain: "WebFetch(domain:${domain})"))
  ];

  mcpAllowRules = lib.pipe ./allow-mcp.nix [
    (path: import path { inherit pkgs; })
    (attrs: attrs.serverNames)
    (map (serverName: "mcp__${serverName}"))
  ];

  readDenyRules = lib.pipe ./deny-read.nix [
    (path: import path { inherit lib pkgs; })
    (attrs: attrs.patterns)
    (map (pattern: "Read(${pattern})"))
  ];

  editDenyRules = lib.pipe ./deny-edit.nix [
    (path: import path { inherit lib; })
    (attrs: attrs.patterns)
    (map (pattern: "Edit(${pattern})"))
  ];

  deniedToolNames = lib.pipe ./deny-tools.nix [
    (path: import path { inherit lib; })
    (attrs: attrs.toolNames)
  ];

  allow = builtins.concatLists [
    webfetchAllowRules
    mcpAllowRules
  ];

  deny = builtins.concatLists [
    readDenyRules
    editDenyRules
    deniedToolNames
  ];

  permissions = enforcementSettings // {
    inherit allow deny;
  };
in
{
  inherit permissions;
}
