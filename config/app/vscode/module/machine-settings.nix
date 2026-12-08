{
  config,
  dotfilesAbsolutePath,
  appArgs,
  ...
}:
{
  home.file.".vscode-server/data/Machine/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${appArgs.wsl.dotfilesAbsolutePath}/config/app/vscode/wsl/credentials/settings.json";
}
