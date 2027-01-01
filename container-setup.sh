#!/usr/bin/env bash
set -euo pipefail

MARKER_FILE="$HOME/.dotfiles/.dc_setup_done"
if [ -f "$MARKER_FILE" ]; then
  exit 0
fi

for cmd in curl git; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Error: '$cmd' is required. Please install it in your Dockerfile." >&2
    exit 1
  fi
done

curl -fsSL https://mise.run | sh
eval "$("$HOME/.local/bin/mise" activate bash)"

curl -fsSL https://antigravity.google/cli/install.sh | bash
curl -fsSL https://raw.githubusercontent.com/microsoft/apm/main/install.sh | sh

mise use -g \
  helix@latest \
  herdr@latest \
  hunk@latest \
  gh@latest \
  node@lts \
  npm:typescript@latest \
  npm:prettier@latest

if gh auth status >/dev/null 2>&1; then
  gh auth setup-git
fi

mkdir -p "$HOME/.dotfiles"

cat << 'EOF' > "$HOME/.dotfiles/.customrc"
if [ -x "$HOME/.local/bin/mise" ]; then
  eval "$("$HOME/.local/bin/mise" activate bash)"
fi

if [ "$TERM" = "xterm" ] || [ -z "$TERM" ]; then
  export TERM="xterm-256color"
fi

export EDITOR="hx"
export VISUAL="hx"
EOF

mkdir -p "$HOME/.config/herdr"
cat << 'EOF' > "$HOME/.config/herdr/config.toml"
[terminal]
default_shell = "/bin/bash"
new_cwd = "current"
EOF

mkdir -p "$HOME/.config/helix"
cat << 'EOF' > "$HOME/.config/helix/config.toml"
[editor.lsp]
display-inlay-hints = true
EOF

cat << 'EOF' > "$HOME/.config/helix/languages.toml"
[language-server.tsc]
command = "tsc"
args = ["--lsp", "--stdio"]

[language-server.tsc.config.typescript.inlayHints]
parameterNames = { enabled = "all" }
parameterTypes = { enabled = true }
variableTypes = { enabled = true }
propertyDeclarationTypes = { enabled = true }
functionLikeReturnTypes = { enabled = true }
enumMemberValues = { enabled = true }

[[language]]
name = "typescript"
language-servers = ["tsc"]
auto-format = true
formatter = { command = "prettier", args = ["--parser", "typescript"] }

[[language]]
name = "tsx"
language-servers = ["tsc"]
auto-format = true
formatter = { command = "prettier", args = ["--parser", "typescript"] }
EOF

mkdir -p "$HOME/.gemini/antigravity-cli"
cat << 'EOF' > "$HOME/.gemini/antigravity-cli/settings.json"
{
  "agentMode": "accept-edits",
  "permissions": {
    "allow": [
      "write_file(*)",
      "command(*)"
    ],
    "ask": [
      "command(git push)",
      "command(curl)",
      "command(wget)"
    ],
    "deny": [
      "command(rm -rf)",
      "command(git push --force)",
      "command(git push -f)",
      "command(git reset --hard)",
      "command(sudo)"
    ]
  }
}
EOF

touch "$HOME/.bashrc"
if ! grep -qF '.dotfiles/.customrc' "$HOME/.bashrc"; then
  cat << 'EOF' >> "$HOME/.bashrc"

[ -f "$HOME/.dotfiles/.customrc" ] && source "$HOME/.dotfiles/.customrc"
EOF
fi

touch "$MARKER_FILE"
echo "Setup complete! Open a new terminal or run 'source ~/.bashrc' to apply changes."
