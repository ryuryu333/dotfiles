{ pkgs }:
let
  nodejs = pkgs.nodejs_26;

  nodeModules = pkgs.importNpmLock.buildNodeModules {
    inherit nodejs;
    npmRoot = ./src;
  };

  moduleDirectory = "${nodeModules}/node_modules";

  targetFiles = ''-- "$@"'';

  markdownlintCli2Command =
    let
      binary = "${moduleDirectory}/.bin/markdownlint-cli2";
      bundledConfig = "--config ${./src/markdownlint-cli2}/.markdownlint-cli2.jsonc";
    in
    "${binary} ${bundledConfig} ${targetFiles}";

  textlintCommand =
    let
      binary = "${moduleDirectory}/.bin/textlint";
      bundledConfig = "--config ${./src/textlint}/.textlintrc.json";
      noIgnoreFile = "--ignore-path /dev/null";
      bundledRules = "--rules-base-directory ${moduleDirectory}";
    in
    "${binary} ${bundledConfig} ${noIgnoreFile} ${bundledRules} ${targetFiles}";
in
pkgs.writeShellApplication {
  name = "my-md-lint";
  runtimeInputs = [ nodejs ];
  text = ''
    status=0
    ${markdownlintCli2Command} || status=1
    ${textlintCommand} || status=1
    exit "$status"
  '';
}
