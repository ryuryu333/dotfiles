{
  self,
  pkgs,
  system,
}:
{
  config = pkgs.mkShell {
    packages = with pkgs; [
      go-task
      nickel
      nls
      gawk
      (bats.withLibraries (p: [
        p.bats-assert
        p.bats-support
      ]))
      jq
      nixfmt
      dotnet-sdk_10
    ];
  };
  infra = pkgs.mkShell {
    packages = with pkgs; [
      go-task
      nls
      nickel
      terraform
      google-cloud-sdk
      gh
    ];
    shellHook = ''
      export NICKEL_IMPORT_PATH="$PWD/infra/github"
    '';
  };
  telemetry =
    let
      claudeCode = self.exports.${system}.claude-code;
    in
    pkgs.mkShell {
      packages = with pkgs; [
        go-task
        bash
        curl
        jq
        nixfmt
      ];
      env.${claudeCode.mcpConfigVariable.name} = "${claudeCode.mcpConfigs.greptimedb-mcp-server}";
    };
  default = self.devShells.${system}.config;
}
