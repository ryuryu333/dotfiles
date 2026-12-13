{
  home.shellAliases = {
    prmerge = "gh pr create --fill && gh pr merge --merge";
    gmain = ''
      git switch main &&
      git pull origin main &&
      git branch --merged main --format='%(refname:short)' |
      grep -Fxv main |
      xargs git branch -d
    '';
    greset = "git reset --soft HEAD^1";
    reload = ''
      nix develop -c true &&
      rm -rf .direnv &&
      direnv exec . true &&
      .direnv/bin/nix-direnv-reload &&
      direnv reload
    '';
  };
}
