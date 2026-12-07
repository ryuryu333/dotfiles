VS Code の設定管理

原則、設定の変更は dotfiles にて実施する。
VS Code による非明示的な自動変更は、Git の差分を用いで把握する。

Windows の初回設定

既定プロファイルのユーザー設定の実体は dotfiles に置き、Windows ホスト側にリンクを作る。
WSL のシェルで実行する。

    cp --remove-destination -- /mnt/c/Users/sakur/AppData/Roaming/Code/User/settings.json "$HOME/dev/dotfiles/config/app/vscode/windows/credentials/settings.json"

コピーが完了したらホスト側の元ファイルを削除する。

    rm -- /mnt/c/Users/sakur/AppData/Roaming/Code/User/settings.json

ホスト側の同じ場所に管理者権限でリンクを作る。
Windows のユーザーアカウント制御が表示されたら承認する。

    powershell.exe -NoProfile -Command 'exit (Start-Process cmd.exe -Verb RunAs -WorkingDirectory C:\Windows -Wait -PassThru -ArgumentList /d,/c,mklink,C:\Users\sakur\AppData\Roaming\Code\User\settings.json,\\wsl.localhost\NixEnv\home\ryu\dev\dotfiles\config\app\vscode\windows\credentials\settings.json).ExitCode'

WSL

リモート設定の実体はリポジトリ内の ./wsl/credentials/settings.json に置く。
home manager で書き込み可能リンクとして配布する。
