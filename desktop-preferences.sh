#!/usr/bin/env bash
set -euo pipefail

# This script applies the portable GNOME preferences collected from the source
# desktop. Run as the logged-in desktop user, not with sudo.
if [[ "${XDG_CURRENT_DESKTOP:-}" != *GNOME* ]] || ! command -v gsettings >/dev/null 2>&1; then
  echo "GNOME session not detected; skipping desktop preferences."
  exit 0
fi

has_schema() {
  gsettings list-schemas | grep -qx "$1"
}

dock_schema=org.gnome.shell.extensions.dash-to-dock
if has_schema "$dock_schema"; then
  gsettings set "$dock_schema" dock-position 'BOTTOM'
  gsettings set "$dock_schema" dash-max-icon-size 48
  gsettings set "$dock_schema" dock-fixed false
  gsettings set "$dock_schema" extend-height true
fi

# Keep this machine's requested everyday apps on the dock when installed.
if has_schema org.gnome.shell; then
  favorites=()
  for app in google-chrome.desktop org.gnome.Nautilus.desktop code_code.desktop; do
    if [[ -f "/usr/share/applications/$app" || -f "$HOME/.local/share/applications/$app" || -f "/var/lib/snapd/desktop/applications/$app" ]]; then
      favorites+=("'$app'")
    fi
  done
  if ((${#favorites[@]})); then
    joined=$(IFS=,; echo "${favorites[*]}")
    gsettings set org.gnome.shell favorite-apps "[$joined]"
  fi
fi

# This desktop is configured not to suspend automatically while on AC power.
power_schema=org.gnome.settings-daemon.plugins.power
if has_schema "$power_schema"; then
  gsettings set "$power_schema" sleep-inactive-ac-timeout 3600
  gsettings set "$power_schema" sleep-inactive-ac-type 'nothing'
fi

echo "Portable GNOME preferences applied."
