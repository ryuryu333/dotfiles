{ lib, ... }:
{
  programs.claude-code.skills = lib.pipe ../skills [
    lib.filesystem.listFilesRecursive
    (builtins.filter (lib.hasSuffix ".md"))
    (map (
      skillFilePath:
      let
        skillName = lib.removeSuffix ".md" (baseNameOf skillFilePath);
      in
      {
        ${skillName} = skillFilePath;
      }
    ))
    lib.mkMerge
  ];
}
