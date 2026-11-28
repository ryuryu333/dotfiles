{ hostPlatform, ... }:
{
  config = {
    nixpkgs.hostPlatform = hostPlatform;
  };
}
