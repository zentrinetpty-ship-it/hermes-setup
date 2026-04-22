#!/bin/bash
# ═══════════════════════════════════════════════════════
# Hermes Workspace + Projects Free Cloud Uploader
# Uploads to transfer.sh (14 days retention, 10GB max)
# Falls back to 0x0.st (30 days, 512MB max)
# ═══════════════════════════════════════════════════════

set -eu

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

UPLOAD_TARGET="${1:-all}"   # all, videoforge, cleanic, launch, skills, hermes
SERVICE="${2:-transfer}"     # transfer, 0x0, bin, catbox
BACKUP_DIR="${HOME}/Hermes-Backups"
echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}   HERMES FREE CLOUD UPLOADER${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════${NC}"
echo ""
echo "Upload target: $UPLOAD_TARGET"
echo "Service: $SERVICE"
echo ""

upload_transfer() {
    local file="$1"
    echo -e "${YELLOW}  Uploading to transfer.sh...${NC}"
    curl --progress-bar --upload-file "$file" "https://transfer.sh/$(basename "$file")"
}

upload_0x0() {
    local file="$1"
    echo -e "${YELLOW}  Uploading to 0x0.st...${NC}"
    curl --progress-bar -F "file=@$file" "https://0x0.st"
}

upload_bin() {
    local file="$1"
    echo -e "${YELLOW}  Uploading to bashupload.com...${NC}"
    curl --progress-bar --upload-file "$file" "https://bashupload.com/"
}

upload_catbox() {
    local file="$1"
    echo -e "${YELLOW}  Uploading to catbox.moe...${NC}"
    curl --progress-bar -F "reqtype=fileupload" -F "fileToUpload=@$file" "https://litterbox.catbox.moe/resources/internals/api.php"
}

upload() {
    local file="$1"
    local url=""
    case "$SERVICE" in
        transfer)
            url=$(upload_transfer "$file")
            ;;
        0x0)
            url=$(upload_0x0 "$file")
            ;;
        bin)
            url=$(upload_bin "$file")
            ;;
        catbox)
            url=$(upload_catbox "$file")
            ;;
        *)
            echo -e "${RED}Unknown service: $SERVICE${NC}"
            exit 1
            ;;
    esac
    echo ""
    echo -e "${GREEN}  URL: $url${NC}"
    echo "$url"
}

# ─── Create archives ────────────────────────────────────
mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
URLS=""

# ─── VideoForge ───────────────────────────────────────
if [[ "$UPLOAD_TARGET" == "all" || "$UPLOAD_TARGET" == "videoforge" ]]; then
    echo -e "${CYAN}[1] VideoForge project${NC}"
    ARCHIVE="${BACKUP_DIR}/videoforge_backup_${TIMESTAMP}.tar.gz"
    tar -czf "$ARCHIVE" -C ~/workspace VideoForge/
    echo "  Size: $(du -sh "$ARCHIVE" | cut -f1)"
    URL=$(upload "$ARCHIVE")
    URLS="${URLS}VideoForge: $URL\n"
fi

# ─── Cleanic Launch Video ─────────────────────────────
if [[ "$UPLOAD_TARGET" == "all" || "$UPLOAD_TARGET" == "cleanic" ]]; then
    echo -e "${CYAN}[2] Cleanic Launch Video${NC}"
    ARCHIVE="${BACKUP_DIR}/cleanic_backup_${TIMESTAMP}.tar.gz"
    tar -czf "$ARCHIVE" -C ~/workspace cleanic-launch-video/
    echo "  Size: $(du -sh "$ARCHIVE" | cut -f1)"
    URL=$(upload "$ARCHIVE")
    URLS="${URLS}Cleanic: $URL\n"
fi

# ─── Launch Video ─────────────────────────────────────
if [[ "$UPLOAD_TARGET" == "all" || "$UPLOAD_TARGET" == "launch" ]]; then
    echo -e "${CYAN}[3] Launch Video${NC}"
    ARCHIVE="${BACKUP_DIR}/launch_video_backup_${TIMESTAMP}.tar.gz"
    tar -czf "$ARCHIVE" -C ~/workspace launch-video/
    echo "  Size: $(du -sh "$ARCHIVE" | cut -f1)"
    URL=$(upload "$ARCHIVE")
    URLS="${URLS}Launch: $URL\n"
fi

# ─── Skills ───────────────────────────────────────────
if [[ "$UPLOAD_TARGET" == "all" || "$UPLOAD_TARGET" == "skills" ]]; then
    echo -e "${CYAN}[4] Workspace Skills${NC}"
    ARCHIVE="${BACKUP_DIR}/workspace_skills_backup_${TIMESTAMP}.tar.gz"
    tar -czf "$ARCHIVE" -C ~/workspace skills/
    echo "  Size: $(du -sh "$ARCHIVE" | cut -f1)"
    URL=$(upload "$ARCHIVE")
    URLS="${URLS}Skills: $URL\n"
fi

# ─── Hermes Backup ────────────────────────────────────
if [[ "$UPLOAD_TARGET" == "all" || "$UPLOAD_TARGET" == "hermes" ]]; then
    echo -e "${CYAN}[5] Hermes Full Backup${NC}"
    # Use the latest backup
    LATEST=$(ls -t "$BACKUP_DIR"/hermes_backup_*.tar.gz 2>/dev/null | head -1)
    if [ -f "$LATEST" ]; then
        echo "  Source: $(basename "$LATEST")"
        echo "  Size: $(du -sh "$LATEST" | cut -f1)"
        URL=$(upload "$LATEST")
        URLS="${URLS}Hermes: $URL\n"
    else
        echo -e "${YELLOW}  No Hermes backup found, run backup-hermes.sh first${NC}"
    fi
fi

# ─── Summary ──────────────────────────────────────────
echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}   UPLOAD COMPLETE${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo ""
echo "Service: $SERVICE"

if [ -n "$URLS" ]; then
    echo ""
    echo "Download URLs:"
    echo ""
    echo -e "${CYAN}$(printf "$URLS")${NC}"
    echo ""
    # Save to file
    echo -e "UPLOADED $(date -Iseconds)\n$(printf "$URLS")" > "${BACKUP_DIR}/upload_urls_${TIMESTAMP}.txt"
    echo "Saved to: ${BACKUP_DIR}/upload_urls_${TIMESTAMP}.txt"
fi

echo ""
echo "Retention:"
echo "  transfer.sh: 14 days"
echo "  0x0.st:      30+ days"
echo "  catbox:      permanent (best for Hermes config)"
echo "  bashupload:  3 days"
echo ""
