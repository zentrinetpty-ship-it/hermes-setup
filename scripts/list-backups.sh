#!/bin/bash
# List all Hermes backups with sizes

echo ""
echo "=== HERMES BACKUPS ==="
echo ""

if [ -d "$HOME/Hermes-Backups" ]; then
    ls -lh "$HOME/Hermes-Backups/"*.tar.gz 2>/dev/null | awk '{ print $5 "  " $9 }' | while read size path; do
        echo "  $size  $(basename $path)"
    done
    echo ""
    echo "Total backups: $(ls -1 "$HOME/Hermes-Backups/"*.tar.gz 2>/dev/null | wc -l)"
else
    echo "No backup directory found at ~/Hermes-Backups"
fi
echo ""
