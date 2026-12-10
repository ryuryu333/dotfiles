{
  # Main desktop PC, Windows 11, WSL (Ubuntu 22.04.5 LTS)
  wsl = {
    hostPlatform = "x86_64-linux";
    user = "ryu";
    hostname = "main";
    home = "/home/ryu";
    dotfilesAbsolutePath = "/home/ryu/dev/dotfiles";
  };
  # MacBook Pro M1
  mac = {
    hostPlatform = "aarch64-darwin";
    user = "ryu";
    hostname = "MacBook"; # home-manger 単独の時：MacBook.local
    home = "/Users/ryu";
  };
}
