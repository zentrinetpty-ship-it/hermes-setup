#!/bin/bash
# ═══════════════════════════════════════════════════════
# Hermes Full System Backup Script
# Backs up: configs, projects, skills, vault, services
# Optional: Ollama LLM models (4.4GB extra)
# ═══════════════════════════════════════════════════════

set -euo pipefail

# ─── Configuration ────────────────────────────────────
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="hermes_backup_${TIMESTAMP}"
BACKUP_DIR="${1:-$HOME/Hermes-Backups}"
INCLUDE_MODELS="${2:-no}"
FULL_PATH="${BACKUP_DIR}/${BACKUP_NAME}"
ARCHIVE="${BACKUP_DIR}/${BACKUP_NAME}.tar.gz"

# ─── Colors ───────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# ─── Header ───────────────────────────────────────────
echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}   HERMES FULL SYSTEM BACKUP${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════${NC}"
echo ""
echo -e "Timestamp: ${TIMESTAMP}"
echo -e "Backup dir: ${BACKUP_DIR}"
echo -e "Include Ollama models: ${INCLUDE_MODELS}"
echo ""

# ─── Create backup dir ────────────────────────────────
mkdir -p "${FULL_PATH}"
cd "${FULL_PATH}"

# ─── 1. Hermes Core (configs, memory, skills) ─────────
echo -e "${YELLOW}[1/8] Backing up Hermes core...${NC}"
mkdir -p hermes/

# .env (has API keys - critical)
cp ~/.hermes/.env hermes/

# memories
cp -r ~/.hermes/memories hermes/ 2>/dev/null || true

# custom skills + all skills (they're compact, only 12M total)
mkdir -p hermes/skills/
cp -r ~/.hermes/skills/cross-session-memory hermes/skills/ 2>/dev/null || true
cp -r ~/.hermes/skills/kokoro-tts hermes/skills/ 2>/dev/null || true
cp -r ~/.hermes/skills/pollinations-image hermes/skills/ 2>/dev/null || true
# Default skills from Hermes (these are safe to re-download from skill registry too)
cp -r ~/.hermes/skills/custom* hermes/skills/ 2>/dev/null || true
cp -r ~/.hermes/skills/*-0.1.0 hermes/skills/ 2>/dev/null || true
cp -r ~/.hermes/skills/*-1.0.0 hermes/skills/ 2>/dev/null || true
cp -r ~/.hermes/skills/*-2.0.0 hermes/skills/ 2>/dev/null || true

# logs
cp -r ~/.hermes/logs hermes/ 2>/dev/null || true

# checkpoints
cp -r ~/.hermes/checkpoints hermes/ 2>/dev/null || true

# pairing info
cp -r ~/.hermes/pairing hermes/ 2>/dev/null || true

# scripts
mkdir -p hermes/scripts/
cp -r ~/.hermes/scripts/* hermes/scripts/ 2>/dev/null || true

echo -e "${GREEN}  Done${NC}"

# ─── 2. Workspace Projects ────────────────────────────
echo -e "${YELLOW}[2/8] Backing up workspace projects...${NC}"
mkdir -p workspace/
cp -r ~/workspace/VideoForge workspace/ 2>/dev/null || true
cp -r ~/workspace/launch-video workspace/ 2>/dev/null || true
cp -r ~/workspace/cleanic-launch-video workspace/ 2>/dev/null || true
cp -r ~/workspace/skills workspace/custom-skills 2>/dev/null || true
echo -e "${GREEN}  Done${NC}"

# ─── 3. Obsidian Vault ────────────────────────────────
echo -e "${YELLOW}[3/8] Backing up Obsidian vault...${NC}"
cp -r ~/Documents/Obsidian\ Vault . 2>/dev/null || echo "  No vault found, skipping"
echo -e "${GREEN}  Done${NC}"

# ─── 4. Systemd Services ────────────────────────────
echo -e "${YELLOW}[4/8] Backing up systemd service files...${NC}"
mkdir -p systemd/

# User services
cp ~/.config/systemd/user/hermes-gateway.service systemd/ 2>/dev/null || true
cp ~/.config/systemd/user/kokoro.service systemd/ 2>/dev/null || true

# System services
cp /etc/systemd/system/ollama.service systemd/ 2>/dev/null || true
cp /etc/systemd/system/hermes-telegram-gateway.service systemd/ 2>/dev/null || true

echo -e "${GREEN}  Done${NC}"

# ─── 5. Hermes Images ─────────────────────────────────
echo -e "${YELLOW}[5/8] Backing up generated images...${NC}"
mkdir -p hermes-images/
cp -r /mnt/c/Users/Administrator/Desktop/Hermes\ Images/* hermes-images/ 2>/dev/null || echo "  No images found, skipping"
echo -e "${GREEN}  Done${NC}"

# ─── 6. Kokoro TTS (scripts + config, NOT models) ─────
echo -e "${YELLOW}[6/8] Backing up Kokoro TTS...${NC}"
mkdir -p kokoro/
# The service file points to scripts, which we already have in skills
# But let's also grab any venv if it still exists
if [ -d /tmp/kokoro-tts-env ]; then
    echo -e "${YELLOW}  WARNING: Kokoro venv at /tmp/kokoro-tts-env found.${NC}"
    echo -e "${YELLOW}  /tmp data is temporary and may be lost on reboot.${NC}"
    echo -e "${YELLOW}  Consider reinstalling Kokoro after restore.${NC}"
fi
echo -e "${GREEN}  Done${NC}"

# ─── 7. Ollama Models (Optional) ──────────────────────
echo -e "${YELLOW}[7/8] Ollama models...${NC}"
if [ "${INCLUDE_MODELS}" == "yes" ]; then
    echo -e "${CYAN}  Including Ollama models (~4.4GB)...${NC}"
    mkdir -p ollama/
    cp -r /usr/share/ollama/.ollama ollama/ 2>/dev/null || true
    cp /usr/local/bin/ollama ollama/ 2>/dev/null || true
    echo -e "${GREEN}  Done${NC}"
else
    echo -e "${YELLOW}  SKIPPED (use 'yes' as 2nd arg to include)${NC}"
    echo -e "${YELLOW}  To re-download later: ollama pull hermes3${NC}"
fi

# ─── 8. Package lists ─────────────────────────────────
echo -e "${YELLOW}[8/8] Generating package manifests...${NC}"
# Current Python packages (user venvs)
pip freeze > manifest_python_packages.txt 2>/dev/null || true

# Node packages in workspace projects
if [ -f ~/workspace/VideoForge/frontend/package.json ]; then
    cp ~/workspace/VideoForge/frontend/package.json manifest_videoforge_frontend.json 2>/dev/null || true
fi
if [ -f ~/workspace/VideoForge/backend/requirements.txt ]; then
    cp ~/workspace/VideoForge/backend/requirements.txt manifest_videoforge_backend.txt 2>/dev/null || true
fi

# System info
{
    echo "=== BACKUP MANIFEST ==="
    echo "Date: $(date -Iseconds)"
    echo "User: $(whoami)"
    echo "Host: $(hostname)"
    echo "Kernel: $(uname -r)"
    echo ""
    echo "=== DIRS BACKED UP ==="
    echo "~/.hermes/ (configs, .env, memories, skills, scripts)"
    echo "~/workspace/ (VideoForge, launch-video, custom skills)"
    echo "~/Documents/Obsidian Vault/"
    echo "~/.config/systemd/user/ (service files)"
    echo "Hermes Images/"
    echo ""
    echo "=== SYSTEMD SERVICES ==="
    systemctl --user is-active hermes-gateway 2>/dev/null || true
    systemctl --user is-active kokoro 2>/dev/null || true
    systemctl is-active ollama 2>/dev/null || true
    } > manifest_system_info.txt

echo -e "${GREEN}  Done${NC}"

# ─── Package Archive ──────────────────────────────────
echo ""
echo -e "${CYAN}[Packaging] Creating compressed archive...${NC}"
cd "${BACKUP_DIR}"
tar -czf "${ARCHIVE}" "${BACKUP_NAME}/"

# ─── Cleanup raw dir ──────────────────────────────────
rm -rf "${FULL_PATH}"

# ─── Summary ──────────────────────────────────────────
ARCHIVE_SIZE=$(du -sh "${ARCHIVE}" | cut -f1)

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}   BACKUP COMPLETE${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo ""
echo -e "Archive: ${CYAN}${ARCHIVE}${NC}"
echo -e "Size:    ${CYAN}${ARCHIVE_SIZE}${NC}"
echo ""
echo -e "To restore, extract and run the included restore script."
echo ""

# Also create a quick backup listing file
echo "Latest backup: ${ARCHIVE}" > "${BACKUP_DIR}/latest.txt"
echo "Timestamp: ${TIMESTAMP}" >> "${BACKUP_DIR}/latest.txt"

# ─── Verify links ─────────────────────────────────────
if [ -L /mnt/c/Users/Administrator/Desktop/VideoForge ]; then
    echo -e "${YELLOW}NOTE: Desktop has symlink to VideoForge${NC}"
    echo -e "${YELLOW}  Restore: ln -s ~/workspace/VideoForge /mnt/c/Users/Administrator/Desktop/VideoForge${NC}"
fi

if [ -L /mnt/c/Users/Administrator/Desktop/skills ]; then
    echo -e "${YELLOW}NOTE: Desktop has symlink to skills${NC}"
    echo -e "${YELLOW}  Restore: ln -s ~/workspace/skills /mnt/c/Users/Administrator/Desktop/skills${NC}"
fi
