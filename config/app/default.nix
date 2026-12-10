lib:
let
  dataAggregator = import ./data-aggregator.nix lib;
  dataTransformer = import ./data-transformer.nix lib;

  moduleApiNames = [
    "home-manager-common"
    "home-manager-wsl"
    "home-manager-mac"
    "system-manager"
    "nix-darwin"
  ];

  functionApiNames = [
    "flake-output"
  ];

  buildApis =
    apiNames: transform:
    lib.genAttrs apiNames (
      apiName:
      lib.pipe apiName [
        dataAggregator.get
        transform
      ]
    );
in
lib.mergeAttrsList [
  (buildApis moduleApiNames dataTransformer.combine-modules)
  (buildApis functionApiNames dataTransformer.call-with-pkgs)
]
