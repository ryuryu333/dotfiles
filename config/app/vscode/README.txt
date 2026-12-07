VS Code の設定管理

原則、設定の変更は dotfiles にて実施する。
VS Code による非明示的な自動変更は、Git の差分を用いで把握する。

Windows の初回設定

既定プロファイルのユーザー設定を、WSL 内の dotfiles へリンクする。


    set "VSCODE_USER_DIR=%APPDATA%\Code\User"
    set "VSCODE_DOTFILES_SETTINGS=\\wsl.localhost\NixEnv\home\ryu\dev\dotfiles\config\app\vscode\windows\settings.json"
    if exist "%VSCODE_DOTFILES_SETTINGS%" (
        ren "%VSCODE_USER_DIR%\settings.json" settings.json.before-dotfiles && (
            mklink "%VSCODE_USER_DIR%\settings.json" "%VSCODE_DOTFILES_SETTINGS%" || ren "%VSCODE_USER_DIR%\settings.json.before-dotfiles" settings.json
        )
    ) else (
        echo dotfiles settings file is unavailable
    )
    dir /AL "%VSCODE_USER_DIR%"
    fc /B "%VSCODE_USER_DIR%\settings.json" "%VSCODE_DOTFILES_SETTINGS%"

Windows 版 VS Code のローカルウィンドウで既定プロファイルのユーザー設定を一項目変更する。
dotfiles に差分が出ることを確かめたら、その項目を元に戻す。

    git diff -- config/app/vscode/windows/settings.json

元に戻すときは、VS Code を閉じ、現在の settings.json を別名に退避してから、settings.json.before-dotfiles を settings.json に戻す。

WSL

リモート設定のリンクは Home Manager が作る。
設定ファイルの置き場所は module/machine-settings.nix のリンク先を参照する。
