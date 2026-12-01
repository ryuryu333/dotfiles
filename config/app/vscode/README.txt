windows
dot to home
cp ~/dev/dotfiles/config/app/vscode/windows/settings.json /mnt/c/Users/sakur/AppData/Roaming/Code/User/settings.json

home to dot
cp /mnt/c/Users/sakur/AppData/Roaming/Code/User/settings.json ~/dev/dotfiles/config/app/vscode/windows/settings.json

diff
diff -u /mnt/c/Users/sakur/AppData/Roaming/Code/User/settings.json ~/dev/dotfiles/config/app/vscode/windows/settings.json
