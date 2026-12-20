# setup

## wsl環境作成時
```
curl -fsSL "https://raw.githubusercontent.com/yuasalily/setup/refs/heads/main/wsl-setup.sh" | bash
gh auth login
```

## コンテナ内環境作成時
wsl-setup.shのdcrunで実行した場合は自動で実行されます。

手動実行する場合
```
curl -fsSL "https://raw.githubusercontent.com/yuasalily/setup/refs/heads/main/container-setup.sh" | bash
gh auth login
```
