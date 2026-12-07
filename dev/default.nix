{
  self,
  pkgs,
  system,
}:
let
  commonTools = with pkgs; [
    go-task
    nixfmt
    bash
    jq
    (bats.withLibraries (p: [
      p.bats-assert
      p.bats-support
    ]))
    nickel
    nls
    dotnet-sdk_10
  ];
  npmProject = {
    nodejs = pkgs.nodejs_26;
    npmRoot = ./.;
  };
in
{
  config = pkgs.mkShell {
    packages =
      commonTools
      ++ (with pkgs; [
        gawk
      ]);
  };
  infra = pkgs.mkShell {
    packages =
      commonTools
      ++ (with pkgs; [
        terraform
        google-cloud-sdk
        gh
      ]);
    shellHook = ''
      export NICKEL_IMPORT_PATH="$PWD/infra/github"
    '';
  };
  telemetry =
    let
      claudeCode = self.exports.${system}.claude-code;
    in
    pkgs.mkShell {
      packages =
        commonTools
        ++ (with pkgs; [
          curl
        ]);
      env.${claudeCode.mcpConfigVariable.name} = "${claudeCode.mcpConfigs.greptimedb-mcp-server}";
    };
  node = pkgs.mkShell {
    packages = with pkgs; [
      npmProject.nodejs
      npm-check-updates
    ];
  };
  default = self.devShells.${system}.config;
}
