---
name: kokoro-tts
category: media
description: |
  Manage the Kokoro TTS backend server. Provides auto-start on boot via
  systemd user service, health checks, and voice listing.
  The server runs on localhost:7880 and serves 54 voices.
linked_files:
  templates/kokoro.service: systemd user unit template
  scripts/start-kokoro.sh: wrapper script to launch the FastAPI server
---

# Kokoro TTS Skill

## Overview

Kokoro TTS is a local text-to-speech server running a FastAPI wrapper around
the Kokoro model. It binds to `localhost:7880` and supports 54 voices across
multiple languages.

## Prerequisites

- Python 3.11 virtualenv at `/tmp/kokoro-tts-env`
- Server script at `/tmp/kokoro-tts-server.py`
- systemd user session available (`systemctl --user` works)

## Installation (one-time)

1. Install the systemd user service so it auto-starts on boot:

   ```bash
   mkdir -p ~/.config/systemd/user
   cp ~/.hermes/skills/kokoro-tts/templates/kokoro.service \
      ~/.config/systemd/user/kokoro.service
   systemctl --user daemon-reload
   systemctl --user enable kokoro.service
   systemctl --user start kokoro.service
   ```

2. Verify it is running:

   ```bash
   systemctl --user status kokoro.service
   curl -s http://localhost:7880/health | python3 -m json.tool
   ```

## Commands

| Command | Description |
|---------|-------------|
| `systemctl --user start kokoro` | Start the server now |
| `systemctl --user stop kokoro` | Stop the server |
| `systemctl --user restart kokoro` | Restart the server |
| `systemctl --user status kokoro` | Check status & recent logs |
| `systemctl --user disable kokoro` | Disable auto-start on boot |
| `systemctl --user enable kokoro` | Re-enable auto-start on boot |

## Logs

```bash
journalctl --user -u kokoro -f
```

## Health Check

```bash
curl -s http://localhost:7880/health
```

## Voices

```bash
curl -s http://localhost:7880/voices | python3 -m json.tool
```

## Troubleshooting

- **Port already in use**: Kill the old process (`lsof -i :7880`) then restart.
- **Model fails to load**: Ensure `/tmp/kokoro-tts-env` exists and contains
  `kokoro`, `fastapi`, `uvicorn`, `soundfile`, `numpy`.
- **Permission denied on systemd**: Make sure `systemctl --user` works; if not,
  set `export XDG_RUNTIME_DIR=/run/user/$(id - u)`.
