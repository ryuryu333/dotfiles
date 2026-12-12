{ lib }:
let
  fileNames = ''
    .env
    .envrc
    .bash_profile
    .bashrc
    .gitconfig
    .gitmodules
    .mcp.json
    .profile
    .ripgreprc
    .zprofile
    .zshrc
  '';

  directoryNames = ''
    .git
    .direnv
    .idea
    .vscode
    .claude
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
