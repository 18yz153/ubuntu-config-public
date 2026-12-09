# ubuntu-config-public

Public, reusable setup for Ubuntu desktops. It installs Fcitx 5 for Chinese input, Google Chrome, Visual Studio Code, and GitHub CLI (`gh`). It also applies portable GNOME preferences collected from this desktop.

## Install

```bash
git clone https://github.com/18yz153/ubuntu-config-public.git
cd ubuntu-config-public
./install.sh
```

The script uses APT and Snap and asks for `sudo` when needed. Sign out and back in after installation to activate Fcitx 5 in the desktop session. Configure input methods with `fcitx5-configtool`.

## What is configured

- Fcitx 5 and the Chinese input add-ons.
- Google Chrome, installed from Google's official Debian package.
- Visual Studio Code, installed from the Snap Store. The installer does not copy or create VS Code user settings, extensions, or workspace data; it is a clean installation.
- GitHub CLI from GitHub's official APT repository. After installation, authenticate interactively with `gh auth login --hostname github.com --git-protocol https --web`; the script never stores an account password or token in this repository.
- GNOME dock positioned at the bottom, with the collected icon size and sizing behavior.
- Chrome, Files, and VS Code pinned to the dock when installed.
- Automatic suspend disabled while on AC power, matching this desktop.
- Wallpaper is left as the target Ubuntu release's default because this machine's wallpaper file is specific to Ubuntu 26.04.

The desktop settings are applied only when run inside a GNOME graphical session. They are in `desktop-preferences.sh` so you can rerun them separately.

## Public repository safety

This repository contains setup instructions and generic desktop preferences only. It does not copy browser data, home-directory contents, SSH/GPG keys, tokens, passwords, proxy credentials, hostnames, or other machine-specific configuration. Keep personal credentials in a private repository or password manager.
