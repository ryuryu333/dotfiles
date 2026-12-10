{ pkgs }:
let
  mcpConfigVariable = {
    name = "CLAUDE_WRAPPER_MCP_CONFIG";
    description = "Claude Code の起動ラッパーは、この環境変数の値を加工せず、一つの引数として --mcp-config に渡す。値の形は Claude Code の --mcp-config の仕様に従う。";
  };

  pathPrefixPackages = with pkgs; [
    git
  ];
in
{
  inherit mcpConfigVariable;

  package = pkgs.writeShellApplication {
    name = "claude-process-wrapper";
    text = ''
      export PATH="${pkgs.lib.makeBinPath pathPrefixPackages}:$PATH"

      if [ -n "''${${mcpConfigVariable.name}:-}" ]; then
        exec "$@" --mcp-config "''${${mcpConfigVariable.name}}"
      fi
      exec "$@"
    '';
  };
}
