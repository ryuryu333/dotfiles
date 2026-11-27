{ lib }:
lib.pipe (builtins.readFile ./webfetch-allowed-domain-list.txt) [
  (lib.splitString "\n")
  (builtins.filter (line: line != ""))
  (map (domain: "WebFetch(domain:${domain})"))
]
