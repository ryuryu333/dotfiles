{
  lib,
  pkgs,
  appConfigPath,
  nix-versions,
  ...
}:
let
  appApi = import appConfigPath lib;
in
{
  home.packages =
    with pkgs;
    [
      nixfmt
      tree # ディレクトリ構造を表示
      go-task # task runner
      jq # JSONデータを操作
    ]
    ++ [
      nix-versions.packages.${pkgs.stdenv.hostPlatform.system}.nix-versions
    ];

  imports = [
    appApi.home-manager-common
  ];
}
