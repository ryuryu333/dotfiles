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
    importNpmLock.hooks.linkNodeModulesHook
    self.packages.${system}.my-md-lint
  ];
  npmProject = {
    nodejs = pkgs.nodejs_26;
    npmRoot = ./.;
  };
  npmDeps = pkgs.importNpmLock.buildNodeModules npmProject;
  commonShellHook = ''
    linkNodeModulesHook
    ${(import ./git-hooks.nix { inherit gitHooks system; }).shellHook}
  '';
in
{
  config = pkgs.mkShell {
    packages =
      commonTools
      ++ (with pkgs; [
        gawk
      ]);
    inherit npmDeps;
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
    inherit npmDeps;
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
      inherit npmDeps;
      shellHook = commonShellHook;
    };
  node = pkgs.mkShell {
    packages = with pkgs; [
      npmProject.nodejs
      npm-check-updates
    ];
  };
  default = self.devShells.${system}.config;
}
