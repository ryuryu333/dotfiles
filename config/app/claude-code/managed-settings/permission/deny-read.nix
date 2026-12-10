{ lib, pkgs }:
let
  homeScope = {
    fileNamesWithOptionalDotSuffix = ''
      .env
    '';

    fileExtensions = ''
      key
      p12
      pfx
    '';

    directoryNames = ''
      secrets
      credentials
      .ssh
      .direnv
      .terraform
    '';
  };

  systemScope = {
    patterns = ''
      //etc/ssh/**
      //etc/ssl/private/**
      //run/agenix/**
      //run/agenix.d/**
      //run/secrets/**
      //run/secrets.d/**
    '';
  };

  linuxSystemScope = {
    patterns = ''
      //usr/**
      //opt/**
      //init
    '';
  };

  splitIntoNonEmptyLines =
    text:
    lib.pipe text [
      (lib.splitString "\n")
      (builtins.filter (line: line != ""))
    ];

  homePatterns =
    let
      fileNamePatterns = lib.pipe homeScope.fileNamesWithOptionalDotSuffix [
        splitIntoNonEmptyLines
        (map (fileName: [
          fileName
          "${fileName}.*"
        ]))
        builtins.concatLists
      ];

      fileExtensionPatterns = lib.pipe homeScope.fileExtensions [
        splitIntoNonEmptyLines
        (map (extension: "*.${extension}"))
      ];

      directoryPatterns = lib.pipe homeScope.directoryNames [
        splitIntoNonEmptyLines
        (map (directory: "${directory}/**"))
      ];
    in
    lib.pipe
      [
        fileNamePatterns
        fileExtensionPatterns
        directoryPatterns
      ]
      [
        builtins.concatLists
        (map (relativePattern: "~/**/${relativePattern}"))
      ];

  systemPatterns = lib.pipe systemScope.patterns [
    splitIntoNonEmptyLines
  ];

  linuxSystemPatterns = lib.optionals pkgs.stdenv.hostPlatform.isLinux (
    splitIntoNonEmptyLines linuxSystemScope.patterns
  );

  patterns = homePatterns ++ systemPatterns ++ linuxSystemPatterns;
in
{
  inherit patterns;
}
