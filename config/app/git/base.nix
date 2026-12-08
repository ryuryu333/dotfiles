{ email, appArgs, ... }:
{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "ryuryu333";
        inherit (appArgs) email;
      };
      core.editor = "code --wait";
      init.defaultBranch = "main";
      push.default = "current";
    };
  };

  xdg.configFile."git/ignore".text = "";
}
