{
  config,
  lib,
  pkgs,
  ...
}:
let
  standaloneSettings = lib.pipe ./settings.nix [
    (file: import file { inherit config lib pkgs; })
    (attrs: attrs.standaloneSettings)
  ];
  startCommand = ''
    ${lib.getExe pkgs.greptimedb} standalone start \
      --config-file ${standaloneSettings}
  '';
in
{
  systemd.user.services.greptimedb = {
    Service = {
      ExecStart = startCommand;
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
