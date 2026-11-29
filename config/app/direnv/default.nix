{
  home-manager-common = {
    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
      # nix 運用前提。AI が flake/nix を編集した際、ユーザーレビュー前に環境更新が走るのを防ぐ
      stdlib = ''
        nix_direnv_manual_reload
      '';
    };
  };
}
