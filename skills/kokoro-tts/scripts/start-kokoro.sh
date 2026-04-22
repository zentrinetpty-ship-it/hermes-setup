#!/bin/bash
set -euo pipefail

echo "[Kokoro TTS] Starting server..." >&2

# Activate the virtualenv properly by setting env vars
export VIRTUAL_ENV="/tmp/kokoro-tts-env"
export PATH="/tmp/kokoro-tts-env/bin:$PATH"

# Ensure python can find the packages installed in venv
export PYTHONPATH="/tmp/kokoro-tts-env/lib/python3.11/site-packages${PYTHONPATH:+:$PYTHONPATH}"

# Run the server
cd /tmp
exec /tmp/kokoro-tts-env/bin/python3 /tmp/kokoro-tts-server.py
