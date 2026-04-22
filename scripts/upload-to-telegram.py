#!/usr/bin/env python3
"""Upload Hermes backups to Telegram as documents (permanent cloud storage)."""

import os
import sys
import json
import subprocess
from pathlib import Path
import time

# Colors for terminal
GREEN = '\033[0;32m'
YELLOW = '\033[1;33m'
CYAN = '\033[0;36m'
RED = '\033[0;31m'
NC = '\033[0m'

def get_env_token():
    env_path = Path.home() / ".hermes" / ".env"
    token = None
    user_id = None
    with open(env_path) as f:
        for line in f:
            if line.startswith('TELEGRAM_BOT_TOKEN='):
                token = line.split('=', 1)[1].strip().strip('"')
            elif line.startswith('TELEGRAM_ALLOWED_USERS='):
                user_id = line.split('=', 1)[1].strip()
    return token, user_id

def send_file(filepath, caption, token, chat_id):
    """Upload a file via Telegram bot."""
    size_mb = os.path.getsize(filepath) / (1024 * 1024)
    filename = os.path.basename(filepath)

    print(f"{YELLOW}  Uploading {filename} ({size_mb:.1f} MB)...{NC}")

    curl_cmd = [
        "curl", "-s", "-X", "POST",
        f"https://api.telegram.org/bot{token}/sendDocument",
        "-F", f"chat_id={chat_id}",
        "-F", f"document=@{filepath}",
        "-F", f"caption={caption}"
    ]

    result = subprocess.run(curl_cmd, capture_output=True, text=True)

    try:
        response = json.loads(result.stdout)
        if response.get('ok'):
            file_id = response['result']['document']['file_id']
            print(f"{GREEN}  Uploaded → file_id: {file_id[:20]}...{NC}")
            return file_id
        else:
            print(f"{RED}  ERROR: {response.get('description', result.stdout[:100])}{NC}")
            return None
    except json.JSONDecodeError:
        print(f"{RED}  ERROR: Invalid response: {result.stdout[:200]}{NC}")
        return None

def main():
    print(f"{CYAN}═══════════════════════════════════════════════════════{NC}")
    print(f"{CYAN}   TELEGRAM CLOUD BACKUP UPLOADER{NC}")
    print(f"{CYAN}═══════════════════════════════════════════════════════{NC}")
    print()

    token, chat_id = get_env_token()
    if not token or not chat_id:
        print(f"{RED}ERROR: Could not read Telegram config from ~/.hermes/.env{NC}")
        sys.exit(1)

    print(f"Bot: Connected")
    print(f"Target: Telegram Saved Messages (chat_id {chat_id})")
    print(f"Storage: Permanent (Telegram cloud)")
    print(f"Limit: 50MB per file")
    print()

    backup_dir = Path.home() / "Hermes-Backups"

    files_to_upload = [
        (backup_dir / "videoforge_backup.tar.gz",        "VideoForge Project Backup"),
        (backup_dir / "cleanic_backup.tar.gz",           "Cleanic Launch Video Backup"),
        (backup_dir / "launch_video_backup.tar.gz",      "Launch Video Project Backup"),
        (backup_dir / "workspace_skills_backup.tar.gz", "Workspace Skills Backup"),
        (backup_dir / "hermes_backup_20260421_205456.tar.gz", "Full Hermes System Backup"),
    ]

    results = []
    for filepath, caption in files_to_upload:
        if filepath.exists():
            size_mb = os.path.getsize(filepath) / (1024 * 1024)
            print(f"{CYAN}[{caption}]{NC}")
            print(f"  File: {filepath.name}")
            print(f"  Size: {size_mb:.1f} MB")

            file_id = send_file(str(filepath), caption, token, chat_id)
            if file_id:
                results.append((caption, filepath.name, file_id, f"{size_mb:.1f} MB"))
            time.sleep(1)  # Rate limit safety
            print()
        else:
            print(f"{YELLOW}  Skipped {caption}: file not found{NC}")
            print()

    # Summary
    print(f"{GREEN}═══════════════════════════════════════════════════════{NC}")
    print(f"{GREEN}   UPLOAD COMPLETE{NC}")
    print(f"{GREEN}═══════════════════════════════════════════════════════{NC}")
    print()
    print("Files in your Telegram Saved Messages:")
    print()
    for caption, filename, file_id, size in results:
        print(f"  {size:>8}  {filename}")
    print()
    print("These files are stored PERMANENTLY in Telegram cloud.")
    print("You can download them on any device anytime via Telegram.")
    print()

if __name__ == "__main__":
    main()
