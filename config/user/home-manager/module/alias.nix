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
    reload = "nix-direnv-reload";
  };
}
