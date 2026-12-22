lib:
let
  dataAggregator = import ./data-aggregator.nix lib;
  dataTransformer = import ./data-transformer.nix lib;
  apiValidator = import ./api-validator.nix lib;

  moduleApiNames = [
    "homeManagerCommon"
    "homeManagerWsl"
    "homeManagerMac"
    "systemManager"
    "nixDarwin"
  ];

  functionApiNames = [
    "flakeOutput"
    "flakePackage"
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

  validationResult =
    lib.pipe
      [
        moduleApiNames
        functionApiNames
      ]
      [
        builtins.concatLists
        (validApiNames: apiValidator.validate validApiNames dataAggregator)
      ];
in
assert lib.assertMsg validationResult.isValid validationResult.message;
lib.mergeAttrsList [
  (buildApis moduleApiNames dataTransformer.combineModules)
  (buildApis functionApiNames dataTransformer.callWithPkgs)
]
