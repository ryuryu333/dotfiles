{ lib }:
let
  domainListText = ''
    github.com
    api.github.com
    raw.githubusercontent.com
    docs.cloud.google.com
    code.claude.com
    json.schemastore.org
  '';

  domains = lib.pipe domainListText [
    (lib.splitString "\n")
    (builtins.filter (line: line != ""))
  ];
in
{
  inherit domains;
}
