#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
  echo "Run this script as your normal user: ./install.sh" >&2
  exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo is required to install packages." >&2
  exit 1
fi

sudo apt-get update
sudo apt-get install -y \
  ca-certificates \
  curl \
  fcitx5 \
  fcitx5-chinese-addons \
  im-config \
  snapd

if ! command -v gh >/dev/null 2>&1; then
  # Install GitHub CLI from the official GitHub-maintained APT repository.
  sudo install -d -m 0755 /etc/apt/keyrings
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
  sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y gh
else
  echo "GitHub CLI already installed; skipping."
fi

im-config -n fcitx5

if ! command -v snap >/dev/null 2>&1; then
  echo "Snap is not available after installing snapd." >&2
  exit 1
fi
if snap list code >/dev/null 2>&1; then
  echo "VS Code already installed; skipping."
else
  sudo snap install code --classic
fi

if command -v google-chrome >/dev/null 2>&1 || \
   command -v google-chrome-stable >/dev/null 2>&1 || \
   dpkg-query -W -f='${Status}' google-chrome-stable 2>/dev/null | grep -q 'install ok installed'; then
  echo "Google Chrome already installed; skipping download."
else
  case "$(dpkg --print-architecture)" in
    amd64) chrome_arch=amd64 ;;
    arm64) chrome_arch=arm64 ;;
    *)
      echo "Google Chrome packages are not available for this architecture: $(dpkg --print-architecture)" >&2
      exit 1
      ;;
  esac

  chrome_deb="$(mktemp --suffix=.deb)"
  trap 'rm -f "$chrome_deb"' EXIT
  curl -fL --retry 3 \
    "https://dl.google.com/linux/direct/google-chrome-stable_current_${chrome_arch}.deb" \
    -o "$chrome_deb"
  sudo apt-get install -y "$chrome_deb"
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
"$script_dir/desktop-preferences.sh"

cat <<'EOF'

Fcitx 5, Google Chrome, and Visual Studio Code are installed.
Fcitx 5 is selected for this user. Sign out and back in to activate it.
VS Code was installed without importing or changing user settings.
To sign in to GitHub, run: gh auth login --hostname github.com --git-protocol https --web
EOF
