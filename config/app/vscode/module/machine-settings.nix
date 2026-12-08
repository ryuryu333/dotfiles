{ config, dotfilesAbsolutePath, ... }:
{
  home.file.".vscode-server/data/Machine/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfilesAbsolutePath}/config/app/vscode/wsl/credentials/settings.json";
}
