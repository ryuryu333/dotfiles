windows
dot to home
cp ~/dev/dotfiles/config/app/vscode/windows/settings.json /mnt/c/Users/sakur/AppData/Roaming/Code/User/settings.json

home to dot
cp /mnt/c/Users/sakur/AppData/Roaming/Code/User/settings.json ~/dev/dotfiles/config/app/vscode/windows/settings.json

diff
diff -u /mnt/c/Users/sakur/AppData/Roaming/Code/User/settings.json ~/dev/dotfiles/config/app/vscode/windows/settings.json

wsl
dot to home
cp ~/dev/dotfiles/config/app/vscode/wsl/settings.json ~/.vscode-server/data/Machine/settings.json

home to dot
cp ~/.vscode-server/data/Machine/settings.json ~/dev/dotfiles/config/app/vscode/wsl/settings.json

diff
diff -u ~/.vscode-server/data/Machine/settings.json ~/dev/dotfiles/config/app/vscode/wsl/settings.json
