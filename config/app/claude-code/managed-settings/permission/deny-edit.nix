{ lib }:
let
  fileNames = ''
    .env
    .envrc
  '';

  directoryNames = ''
    .git
    .direnv
  '';

  splitIntoNonEmptyLines =
    text:
    lib.pipe text [
      (lib.splitString "\n")
      (builtins.filter (line: line != ""))
    ];

  filePatterns = lib.pipe fileNames [
    splitIntoNonEmptyLines
  ];

  directoryPatterns = lib.pipe directoryNames [
    splitIntoNonEmptyLines
    (map (directory: "${directory}/**"))
  ];

  patterns = filePatterns ++ directoryPatterns;
in
{
  inherit patterns;
}
