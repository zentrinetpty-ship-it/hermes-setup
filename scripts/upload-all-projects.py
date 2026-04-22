#!/usr/bin/env python3
"""Upload ALL workspace archives to Telegram cloud."""

import os
import json
import subprocess
from pathlib import Path
import time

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
    size_mb = os.path.getsize(filepath) / (1024 * 1024)
    filename = os.path.basename(filepath)

    print(f"{YELLOW}  Uploading {filename} ({size_mb:.2f} MB)...{NC}")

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
            print(f"{GREEN}  Uploaded successfully{NC}")
            return file_id
        else:
            print(f"{RED}  ERROR: {response.get('description', result.stdout[:100])}{NC}")
            return None
    except json.JSONDecodeError:
        print(f"{RED}  ERROR: {result.stdout[:200]}{NC}")
        return None

def main():
    print(f"{CYAN}═══════════════════════════════════════════════{NC}")
    print(f"{CYAN}   UPLOADING ALL PROJECTS TO TELEGRAM{NC}")
    print(f"{CYAN}═══════════════════════════════════════════════{NC}")
    print()

    token, chat_id = get_env_token()
    if not token or not chat_id:
        print(f"{RED}ERROR: Telegram config not found{NC}")
        return

    backup_dir = Path.home() / "Hermes-Backups"

    files_to_upload = [
        # SOURCE CODE (GitHub-style, clean, reusable)
        ("videoforge_source_code.tar.gz", 
         "VideoForge SOURCE CODE ONLY\n(no venv/node_modules)\nGitHub-ready, ~64KB"),
        
        ("cleanic_complete.tar.gz", 
         "Cleanic Launch Video (full)"),
        
        ("launch_video_complete.tar.gz", 
         "Launch Video Project (full)"),
        
        ("workspace_skills.tar.gz", 
         "Workspace Custom Skills"),
        
        # COMPLETE AS-IS (with venv, runnable immediately)
        ("workspace_complete_20260421.tar.gz", 
         "COMPLETE WORKSPACE (as-is)\nIncludes venv, runnable, ~3.1MB"),
        
        # HERMES SYSTEM BACKUP
        ("hermes_backup_20260421_205456.tar.gz", 
         "Full Hermes System Backup\n(configs, scripts, vault)"),
    ]

    results = []
    for filename, caption in files_to_upload:
        filepath = backup_dir / filename
        if filepath.exists():
            size_mb = os.path.getsize(filepath) / (1024 * 1024)
            print(f"{CYAN}[{filename}]{NC}")
            print(f"  Size: {size_mb:.2f} MB")
            
            file_id = send_file(str(filepath), caption, token, chat_id)
            if file_id:
                results.append((filename, size_mb, file_id))
            time.sleep(1)
            print()
        else:
            print(f"{YELLOW}  Skipped (not found): {filename}{NC}")
            print()

    print(f"{GREEN}═══════════════════════════════════════════════{NC}")
    print(f"{GREEN}   ALL UPLOADS COMPLETE{NC}")
    print(f"{GREEN}═══════════════════════════════════════════════{NC}")
    print()
    for name, size, fid in results:
        print(f"  {size:>6.2f} MB  {name}")
    print()
    print("Saved to your Telegram Saved Messages.")
    print("Files are permanent in Telegram cloud.")

if __name__ == "__main__":
    main()
