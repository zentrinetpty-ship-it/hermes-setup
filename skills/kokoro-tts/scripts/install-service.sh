#!/bin/bash
set -euo pipefail

SERVICE_SRC="${HOME}/.hermes/skills/kokoro-tts/templates/kokoro.service"
SERVICE_DST="${HOME}/.config/systemd/user/kokoro.service"

echo "Installing Kokoro TTS systemd user service..."

mkdir -p "$(dirname "$SERVICE_DST")"
cp "$SERVICE_SRC" "$SERVICE_DST"

# Make wrapper executable
chmod +x "${HOME}/.hermes/skills/kokoro-tts/scripts/start-kokoro.sh"

systemctl --user daemon-reload
systemctl --user enable kokoro.service

echo "Service installed. Starting now..."
systemctl --user start kokoro.service

echo ""
systemctl --user status kokoro.service --no-pager
