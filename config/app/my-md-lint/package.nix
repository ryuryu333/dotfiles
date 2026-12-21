{ pkgs }:
let
  inherit (pkgs) lib;

  nodejs = pkgs.nodejs_26;

  nodeModules = pkgs.importNpmLock.buildNodeModules {
    inherit nodejs;
    npmRoot = ./src;
  };

  moduleDirectory = "${nodeModules}/node_modules";

  markdownlintCli2Binary = "${moduleDirectory}/.bin/markdownlint-cli2";

  textlintBinary = "${moduleDirectory}/.bin/textlint";

  informationCommands = import ./src/information-commands.nix {
    inherit lib markdownlintCli2Binary textlintBinary;
  };

  targetFiles = ''-- "$@"'';

  markdownlintCli2Command =
    let
      bundledConfig = "--config ${./src/markdownlint-cli2}/.markdownlint-cli2.jsonc";
    in
    "${markdownlintCli2Binary} ${bundledConfig} ${targetFiles}";

  textlintCommand =
    let
      bundledConfig = "--config ${./src/textlint}/.textlintrc.json";
      noIgnoreFile = "--ignore-path /dev/null";
      bundledRules = "--rules-base-directory ${moduleDirectory}";
    in
    "${textlintBinary} ${bundledConfig} ${noIgnoreFile} ${bundledRules} ${targetFiles}";
in
pkgs.writeShellApplication {
  name = "my-md-lint";
  runtimeInputs = [
    nodejs
    pkgs.coreutils
  ];
  text = ''
    case "''${1-}" in
    --help)
      ${informationCommands.showHelp}
      exit 0
      ;;
    --version)
      ${informationCommands.showVersions}
      exit 0
      ;;
    --rules)
      ${informationCommands.showRules}
      exit 0
      ;;
    --packages)
      ${informationCommands.showPackages}
      exit 0
      ;;
    --lock)
      ${informationCommands.showLock}
      exit 0
      ;;
    esac

    status=0
    ${markdownlintCli2Command} || status=1
    ${textlintCommand} || status=1
    exit "$status"
  '';
}
