#!/bin/bash
# One-time setup of sttm-preview on Arash's Mac.
#   curl -fsSL https://raw.githubusercontent.com/JashanSingh126/sttm-desktop/preview-tools/install.sh | bash
# Installs the sttm-preview command, a 5-minute background check (launchd) that builds each new
# preview and shows a notification, then opens the current preview once.
set -euo pipefail
SHA=$(git ls-remote https://github.com/JashanSingh126/sttm-desktop.git refs/heads/preview-tools | cut -f1)
RAW="https://raw.githubusercontent.com/JashanSingh126/sttm-desktop/${SHA:-preview-tools}"   # by commit: branch URLs are cached
BIN="$HOME/.local/bin"; mkdir -p "$BIN"
curl -fsSL "$RAW/sttm-preview" -o "$BIN/sttm-preview"; chmod +x "$BIN/sttm-preview"

grep -q '.local/bin' "$HOME/.zshrc" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc"

PL="$HOME/Library/LaunchAgents/org.khalis.sttm-preview.plist"
mkdir -p "$(dirname "$PL")"
cat > "$PL" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>org.khalis.sttm-preview</string>
  <key>ProgramArguments</key><array><string>$BIN/sttm-preview</string><string>--check</string></array>
  <key>StartInterval</key><integer>300</integer>
  <key>RunAtLoad</key><true/>
  <key>LowPriorityIO</key><true/>
  <key>Nice</key><integer>10</integer>
  <key>StandardOutPath</key><string>$HOME/.sttm-preview/launchd.log</string>
  <key>StandardErrorPath</key><string>$HOME/.sttm-preview/launchd.log</string>
</dict></plist>
EOF
mkdir -p "$HOME/.sttm-preview"
# Remember where your Terminal finds npm (nvm, Homebrew...), for the background checks.
NB=$(zsh -lic 'dirname "$(command -v npm)"' 2>/dev/null | tail -1 || true)
[ -n "$NB" ] && [ -x "$NB/npm" ] && echo "$NB" > "$HOME/.sttm-preview/node-bin"
launchctl unload "$PL" 2>/dev/null || true
launchctl load "$PL"
echo "Installed. Opening the current preview now (first build takes about a minute)..."
"$BIN/sttm-preview"
echo
echo "From now on: when a notification says a new build is ready, type: sttm-preview"
echo "Close it: sttm-preview --stop    Remove everything: launchctl unload $PL; rm $PL $BIN/sttm-preview"
