#!/bin/bash
# Fix Telegram configuration in Hermes .env file

ENV_FILE="$HOME/.hermes/.env"

echo "Fixing Telegram configuration in $ENV_FILE..."

# Backup
cp "$ENV_FILE" "$ENV_FILE.backup"
echo "Backup created: $ENV_FILE.backup"

# Find and remove the malformed Telegram lines
grep -n "TELEGRAM_BOT_TOKEN" "$ENV_FILE"

# Extract the chat ID from the Home Channel line
CHAT_ID=$(grep -o -E "TELEGRAM_HOME_CHANNEL=[0-9]+:" "$ENV_FILE" | grep -o -E "[0-9]+" | head -1)
echo "Found chat ID: $CHAT_ID"

# Remove lines 401-403 (the malformed telegram config)
sed -i '401,403d' "$ENV_FILE"

# Add the corrected configuration at the end
if ! grep -q "^TELEGRAM_BOT_TOKEN=" "$ENV_FILE" | grep -v "Congratulation"; then
    cat >> "$ENV_FILE" << EOF

TELEGRAM_BOT_TOKEN=${CHAT_ID}:***
TELEGRAM_ALLOWED_USERS=
TELEGRAM_HOME_CHANNEL=${CHAT_ID}
TELEGRAM_HOME_CHANNEL_NAME=
EOF
fi

echo "Fix complete!"
echo ""
echo "Now add your actual bot token (get it from @BotFather):"
echo "  nano ~/.hermes/.env"
echo ""
echo "Then start Hermes with Telegram:"
echo "  hermes telegram"
