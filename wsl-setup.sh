#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update && sudo apt-get dist-upgrade -y && sudo apt-get autoremove -y

command -v git >/dev/null || sudo apt-get install -y git
git config --global user.name "yuasalily"
git config --global user.email "61197212+yuasalily@users.noreply.github.com"
git config --global init.defaultBranch main
git config --global core.autocrlf input

# --- Docker Engine インストール (Ubuntu公式リポジトリ) ---
for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
  sudo apt-get remove -y "$pkg"
done

sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 非rootユーザーでdockerを実行できるようにグループ追加
sudo groupadd -f docker
sudo usermod -aG docker "$USER"
# --------------------------------------------------------

mkdir -p ~/.dotfiles
touch ~/.dotfiles/.customrc

curl -fsSL "https://raw.githubusercontent.com/wezterm/wezterm/refs/heads/main/assets/shell-integration/wezterm.sh" -o ~/.dotfiles/.wezterm.sh
curl -fsSL https://mise.run | sh
eval "$("$HOME/.local/bin/mise" activate bash)"
curl -fsSL https://raw.githubusercontent.com/devcontainers/cli/main/scripts/install.sh | sh
curl -fsSL https://antigravity.google/cli/install.sh | bash
curl -fsSL https://raw.githubusercontent.com/microsoft/apm/main/install.sh | sh

mise use -g gh@latest

cat << 'EOF' > ~/.dotfiles/.customrc
if [ -f "$HOME/.dotfiles/.wezterm.sh" ]; then
   source ~/.dotfiles/.wezterm.sh
fi

if [ -x "$HOME/.local/bin/mise" ]; then
    eval "$("$HOME/.local/bin/mise" activate bash)"
fi

export PATH="$HOME/.devcontainers/bin:$PATH"
dcrun(){
  local token git_name git_email
  token="$(gh auth token)" || return 1
  git_name="$(git config --global user.name)"
  git_email="$(git config --global user.email)"

  local -a env_args=(
    --remote-env "GH_TOKEN=$token"
    --remote-env "GITHUB_TOKEN=$token"
    --remote-env "GIT_AUTHOR_NAME=$git_name"
    --remote-env "GIT_COMMITTER_NAME=$git_name"
    --remote-env "GIT_AUTHOR_EMAIL=$git_email"
    --remote-env "GIT_COMMITTER_EMAIL=$git_email"
  )

  devcontainer up --workspace-folder . "${env_args[@]}" "$@" && \
  devcontainer exec --workspace-folder . "${env_args[@]}" \
    bash -c '
      curl -fsSL "https://raw.githubusercontent.com/yuasalily/setup/refs/heads/main/container-setup.sh" | bash
      exec bash
    '
}

EOF

touch "$HOME/.bashrc"
if ! grep -qF '.dotfiles/.customrc' "$HOME/.bashrc"; then
cat << 'EOF' >> "$HOME/.bashrc"

[ -f "$HOME/.dotfiles/.customrc" ] && source "$HOME/.dotfiles/.customrc"
EOF
fi

echo "Setup complete! Please restart your terminal to apply the changes."

