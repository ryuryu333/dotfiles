{
  lib,
  markdownlintCli2Binary,
  textlintBinary,
}:
let
  markdownlintCli2VersionCommand = "${markdownlintCli2Binary} --help | head -n 1 || true";

  textlintVersionCommand = ''echo "textlint $(${textlintBinary} --version)"'';

  listFiles =
    directory:
    lib.pipe directory [
      builtins.readDir
      builtins.attrNames
      (map (fileName: "${directory}/${fileName}"))
    ];

  ruleFileArguments =
    lib.pipe
      [ ./markdownlint-cli2 ./textlint ]
      [
        (lib.concatMap listFiles)
        (lib.concatStringsSep " ")
      ];
in
{
  showHelp = "cat ${./help.md}";

  showVersions = ''
    ${markdownlintCli2VersionCommand}
    ${textlintVersionCommand}
  '';

  showRules = "tail -n +1 ${ruleFileArguments}";

  showPackages = "cat ${./package.json}";

  showLock = "cat ${./package-lock.json}";
}
