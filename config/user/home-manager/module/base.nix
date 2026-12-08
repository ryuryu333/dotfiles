{
  user,
  home,
  lib,
  ...
}:
{
  programs.home-manager.enable = true;
  news.display = "silent";

  home = {
    stateVersion = "26.11";
    activation.configureBackups = lib.hm.dag.entryBefore [
      "checkLinkTargets"
    ] "export HOME_MANAGER_BACKUP_EXT=backup";
    username = user;
    homeDirectory = home;
  };

  xdg.enable = true;
}
