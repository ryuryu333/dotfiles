{ lib, ... }:
{
  programs.claude-code.outputStyles = lib.pipe (builtins.readDir ../output-styles) [
    builtins.attrNames
    (builtins.filter (fileName: lib.hasSuffix ".md" fileName))
    (map (
      fileName:
      let
        name = lib.removeSuffix ".md" fileName;
        path = ../output-styles + "/${fileName}";
      in
      lib.nameValuePair name path
    ))
    builtins.listToAttrs
  ];
}
