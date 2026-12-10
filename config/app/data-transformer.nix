lib: {
  combine-modules = modules: {
    imports = builtins.attrValues modules;
  };

  call-with-pkgs =
    functions: pkgs:
    lib.pipe functions [
      (builtins.mapAttrs (_: function: function { inherit pkgs; }))
    ];
}
