lib:
let
  formatUnexpectedApi =
    appName: unexpectedApiNames:
    lib.pipe unexpectedApiNames [
      (lib.concatStringsSep ", ")
      (joinedApiNames: "${appName}: ${joinedApiNames}")
    ];

  buildValidResult = _: {
    isValid = true;
    message = "";
  };

  buildInvalidResult = unexpectedApis: {
    isValid = false;
    message = lib.pipe unexpectedApis [
      (lib.mapAttrsToList formatUnexpectedApi)
      (lib.concatStringsSep "\n")
      (unexpectedApiLines: "unexpected APIs found:\n${unexpectedApiLines}")
    ];
  };
in
{
  validate =
    validApiNames: aggregator:
    lib.pipe validApiNames [
      aggregator.find-unexpected-api
      (
        unexpectedApis:
        if unexpectedApis == { } then buildValidResult unexpectedApis else buildInvalidResult unexpectedApis
      )
    ];
}
