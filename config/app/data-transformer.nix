lib: {
  combineModules = modules: {
    imports = builtins.attrValues modules;
  };

  callWithPkgs =
    functions: pkgs:
    lib.pipe functions [
      (builtins.mapAttrs (_: function: function { inherit pkgs; }))
    ];
}
