{
  gitHooks,
  system,
}:
gitHooks.lib.${system}.run {
  src = ../.;
  hooks.verifyAndCheck = {
    enable = true;
    entry = "nix develop --command task verify check";
    pass_filenames = false;
    always_run = true;
    stages = [ "pre-push" ];
  };
}
