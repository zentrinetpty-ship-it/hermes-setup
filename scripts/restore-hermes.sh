#!/bin/bash
# ═══════════════════════════════════════════════════════
# Hermes System Restore Script
# Extract backup archive then run: ./restore-hermes.sh
# ═══════════════════════════════════════════════════════

set -eu

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

BACKUP_DIR="${1:-.}"
DRY_RUN="${2:-no}"

echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}   HERMES SYSTEM RESTORE${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════${NC}"
echo ""

# Find the most recent backup dir
cd "${BACKUP_DIR}"
BACKUP=$(ls -td hermes_backup_* 2>/dev/null | head -1)

if [ -z "${BACKUP}" ]; then
    echo -e "${RED}ERROR: No backup directory found in ${BACKUP_DIR}${NC}"
    echo "Extract the backup archive first: tar -xzf hermes_backup_*.tar.gz"
    exit 1
fi

echo -e "Source: ${CYAN}${BACKUP}${NC}"
echo ""

# ─── Confirm ──────────────────────────────────────────
if [ "${DRY_RUN}" != "yes" ]; then
    echo -e "${RED}WARNING: This will overwrite existing Hermes files!${NC}"
    read -p "Type 'yes' to proceed: " CONFIRM
    if [ "${CONFIRM}" != "yes" ]; then
        echo "Cancelled."
        exit 0
    fi
fi

# ─── 1. Hermes Core ───────────────────────────────────
echo -e "${YELLOW}[1/6] Restoring Hermes core...${NC}"
mkdir -p ~/.hermes/

# .env
cp "${BACKUP}/hermes/.env" ~/.hermes/.env 2>/dev/null || echo "  No .env in backup"

# memories
cp -r "${BACKUP}/hermes/memories" ~/.hermes/ 2>/dev/null || true

# skills
cp -r "${BACKUP}/hermes/skills/"* ~/.hermes/skills/ 2>/dev/null || true

# checkpoints, logs
cp -r "${BACKUP}/hermes/checkpoints" ~/.hermes/ 2>/dev/null || true
cp -r "${BACKUP}/hermes/logs" ~/.hermes/ 2>/dev/null || true
cp -r "${BACKUP}/hermes/pairing" ~/.hermes/ 2>/dev/null || true
cp -r "${BACKUP}/hermes/scripts" ~/.hermes/ 2>/dev/null || true
echo -e "${GREEN}  Done${NC}"

# ─── 2. Workspace ───────────────────────────────────
echo -e "${YELLOW}[2/6] Restoring workspace projects...${NC}"
mkdir -p ~/workspace/
cp -r "${BACKUP}/workspace/VideoForge" ~/workspace/ 2>/dev/null || true
cp -r "${BACKUP}/workspace/launch-video" ~/workspace/ 2>/dev/null || true
cp -r "${BACKUP}/workspace/custom-skills" ~/workspace/ 2>/dev/null || true
echo -e "${GREEN}  Done${NC}"

# ─── 3. Obsidian Vault ────────────────────────────────
echo -e "${YELLOW}[3/6] Restoring Obsidian vault...${NC}"
mkdir -p ~/Documents/
cp -r "${BACKUP}/Obsidian Vault" ~/Documents/ 2>/dev/null || true
echo -e "${GREEN}  Done${NC}"

# ─── 4. Systemd Services ────────────────────────────
echo -e "${YELLOW}[4/6] Restoring systemd services...${NC}"
mkdir -p ~/.config/systemd/user/
cp "${BACKUP}/systemd/hermes-gateway.service" ~/.config/systemd/user/ 2>/dev/null || true
cp "${BACKUP}/systemd/kokoro.service" ~/.config/systemd/user/ 2>/dev/null || true

# System services need sudo
echo -e "${CYAN}  Ollama service needs sudo to restore to /etc/systemd/${NC}"
echo -e "${CYAN}  Run: sudo cp ${BACKUP}/systemd/ollama.service /etc/systemd/system/${NC}"
echo -e "${GREEN}  User services done${NC}"

# ─── 5. Hermes Images ─────────────────────────────────
echo -e "${YELLOW}[5/6] Restoring images...${NC}"
mkdir -p /mnt/c/Users/Administrator/Desktop/Hermes\ Images/
cp -r "${BACKUP}/hermes-images/"* /mnt/c/Users/Administrator/Desktop/Hermes\ Images/ 2>/dev/null || true
echo -e "${GREEN}  Done${NC}"

# ─── 6. Ollama (Optional) ─────────────────────────────
echo -e "${YELLOW}[6/6] Ollama...${NC}"
if [ -d "${BACKUP}/ollama/.ollama" ]; then
    echo -e "${CYAN}  Models found. Install ollama, then:${NC}"
    echo -e "${CYAN}  sudo cp -r ${BACKUP}/ollama/.ollama /usr/share/ollama/${NC}"
else
    echo -e "${YELLOW}  No models in backup. Re-pull with: ollama pull hermes3${NC}"
fi
echo -e "${GREEN}  Done${NC}"

# ─── Re-initialize Services ─────────────────────────
echo ""
echo -e "${YELLOW}[Post-Restore] Reloading systemd...${NC}"
systemctl --user daemon-reload 2>/dev/null || true

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}   RESTORE COMPLETE${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo ""
echo "Next steps:"
echo "  1. Re-install system deps if on clean machine"
echo "  2. Ensure ollama service is active: sudo systemctl enable --now ollama"
echo "  3. Enable user services:"
echo "     systemctl --user enable hermes-gateway.service"
echo "     systemctl --user enable kokoro.service"
echo "  4. Start services:"
echo "     systemctl --user start hermes-gateway.service"
echo "     systemctl --user start kokoro.service"
echo "  5. Re-install Kokoro venv if needed (see restored service file)"
echo ""
echo "Read manifest_system_info.txt from backup for original system details."
echo ""
