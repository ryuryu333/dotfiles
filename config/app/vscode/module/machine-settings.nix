{ config, dotfiles, ... }:
{
  home.file.".vscode-server/data/Machine/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/app/vscode/wsl/credentials/settings.json";
}
