#!/bin/bash

# Directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load environment variables
if [ -f "$SCRIPT_DIR/.env" ]; then
    source "$SCRIPT_DIR/.env"
else
    echo "Error: .env file not found at $SCRIPT_DIR/.env"
    exit 1
fi

# Create logs directory if not exists
mkdir -p "$SCRIPT_DIR/logs"

# Get time argument or use current time
TIME_ARG="${1:-$(date +%H:%M)}"

# Create message
MESSAGE="⏰ Bangunin aku please! ($TIME_ARG)"

# Step 1: Mark chat as read (biar gak kedetek bot)
# Get chat ID without @c.us for the read endpoint
CHAT_ID_ONLY="${WAHA_CHATS%@*}"
curl -s -X POST "$WAHA_URL/api/chats/$CHAT_ID_ONLY/read?session=default" \
  -H "Content-Type: application/json" \
  -H "X-Api-Key: $WAHA_API_KEY" > /dev/null 2>&1

# Small delay biar lebih natural
sleep 1

# Step 2: Send message
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$WAHA_URL/api/sendText" \
  -H "Content-Type: application/json" \
  -H "X-Api-Key: $WAHA_API_KEY" \
  -d '{"chatId":"'"$WAHA_CHATS"'","message":"'"$MESSAGE"'","session":"default"}')

# Separate body and status code
HTTP_STATUS=$(echo "$RESPONSE" | tail -n1)
HTTP_BODY=$(echo "$RESPONSE" | head -n-1)

# Check result
if [ "$HTTP_STATUS" = "200" ] || [ "$HTTP_STATUS" = "201" ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Reminder sent successfully at $TIME_ARG"
    exit 0
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Error sending reminder. HTTP $HTTP_STATUS"
    echo "Response: $HTTP_BODY"
    exit 1
fi
