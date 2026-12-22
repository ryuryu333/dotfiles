{
  self,
  pkgs,
  system,
  gitHooks,
}:
let
  commonTools = with pkgs; [
    go-task
    treefmt
    nixfmt
    statix
    deadnix
    nixf-diagnose
    bash
    jq
    (bats.withLibraries (p: [
      p.bats-assert
      p.bats-support
    ]))
    nickel
    nls
    dotnet-sdk_10
    self.packages.${system}.my-md-lint
  ];
  commonShellHook = (import ./git-hooks.nix { inherit gitHooks system; }).shellHook;
in
{
  config = pkgs.mkShell {
    packages =
      commonTools
      ++ (with pkgs; [
        gawk
      ]);
    shellHook = commonShellHook;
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
      ${commonShellHook}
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
      shellHook = commonShellHook;
    };
  node = pkgs.mkShell {
    packages = with pkgs; [
      nodejs_26
      npm-check-updates
    ];
  };
  default = self.devShells.${system}.config;
}
