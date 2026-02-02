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

# Log file with today's date
LOG_FILE="$SCRIPT_DIR/logs/reminder-$(date +%Y%m%d).log"

# Get time argument or use current time
TIME_ARG="${1:-$(date +%H:%M)}"

# Create message (tanpa emoji biar gak bikin JSON error)
MESSAGE="Bangunin aku please! ($TIME_ARG)"

# Log function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "=== REMINDER SENDING ==="
log "To: $WAHA_CHATS"
log "Msg: $MESSAGE"

# Step 1: Mark chat as read (biar gak kedetek bot)
CHAT_ID_ONLY="${WAHA_CHATS%@*}"
curl -s -X POST "$WAHA_URL/api/default/chats/$CHAT_ID_ONLY/messages/read" \
  -H "Content-Type: application/json" \
  -H "X-Api-Key: $WAHA_API_KEY" > /dev/null 2>&1

sleep 1

# Step 2: Send message (dengan JSON escaping yang benar)
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$WAHA_URL/api/sendText" \
  -H "Content-Type: application/json" \
  -H "X-Api-Key: $WAHA_API_KEY" \
  -d "{\"chatId\":\"$WAHA_CHATS\",\"message\":\"$MESSAGE\",\"session\":\"default\"}")

HTTP_STATUS=$(echo "$RESPONSE" | tail -n1)

if [ "$HTTP_STATUS" = "200" ] || [ "$HTTP_STATUS" = "201" ]; then
    log "SUCCESS: Message sent at $TIME_ARG"
    exit 0
else
    log "ERROR: HTTP $HTTP_STATUS"
    echo "$RESPONSE" | head -n-1 | tee -a "$LOG_FILE"
    exit 1
fi
