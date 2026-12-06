{ lib }:
let
  unusedToolNames = ''
    RemoteTrigger
    EnterPlanMode
    AskUserQuestion
    NotebookEdit
    LSP
    Monitor
    PowerShell
    Grep
    Glob
    EnterWorktree
    ExitWorktree
  '';

  vscodeExtensionToolNames = ''
    mcp__claude-vscode__getDiagnostics
    mcp__ide__getDiagnostics
    mcp__ide__executeCode
  '';

  splitIntoNonEmptyLines =
    text:
    lib.pipe text [
      (lib.splitString "\n")
      (builtins.filter (line: line != ""))
    ];

  toolNames =
    lib.pipe
      [
        unusedToolNames
        vscodeExtensionToolNames
      ]
      [
        (map splitIntoNonEmptyLines)
        builtins.concatLists
      ];
in
{
  inherit toolNames;
}
