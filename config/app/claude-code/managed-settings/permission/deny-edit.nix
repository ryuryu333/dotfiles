{ lib }:
let
  names = ''
    .env
    .envrc
    .git
    .direnv
    .bash_profile
    .bashrc
    .gitconfig
    .gitmodules
    .mcp.json
    .profile
    .ripgreprc
    .zprofile
    .zshrc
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
in
{
  patterns = splitIntoNonEmptyLines names;
}
