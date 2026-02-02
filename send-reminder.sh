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

# Sweet messages untuk pacar tersayang (WITA time, +1 jam dari server WIB)
case "$TIME_ARG" in
    "08:30")
        MESSAGE="Sayanggg, tolong bangunin aku ya please 🥺 Jangan sampe telat bangunnya, nanti aku susah bangun lagi. Makasih sayang, love you so much! 🤍💕✨"
        ;;
    "08:50")
        MESSAGE="Sayang please bangunin aku dong pleaseee 🙏 Ini udah mau jam 10 WITA, takut telat. Please ya sayang, makasihh! 🫶💗"
        ;;
    "09:00")
        MESSAGE="Sayanggg please tolong bangunin aku, ini udah jam 10 pagi please 🥺 Jangan biarin aku telat, kasian sayang. Love you the most! 💕✨🤍"
        ;;
    *)
        MESSAGE="Bangunin aku please! ($TIME_ARG)"
        ;;
esac

# Log function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "=== REMINDER START ==="
log "To: $WAHA_CHATS"
log "Msg: $MESSAGE"

# Step 1: Mark chat as read
CHAT_ID_ONLY="${WAHA_CHATS%@*}"
READ_RESP=$(curl -s -w "\n%{http_code}" -X POST "$WAHA_URL/api/default/chats/$CHAT_ID_ONLY/messages/read" \
  -H "Content-Type: application/json" \
  -H "X-Api-Key: $WAHA_API_KEY")
READ_STATUS=$(echo "$READ_RESP" | tail -n1)
READ_BODY=$(echo "$READ_RESP" | head -n-1)
log "Read: HTTP $READ_STATUS | $READ_BODY"

sleep 1

# Step 2: Send message
JSON="{\"chatId\":\"$WAHA_CHATS\",\"text\":\"$MESSAGE\",\"session\":\"default\"}"
log "JSON: $JSON"

SEND_RESP=$(curl -s -w "\n%{http_code}" -X POST "$WAHA_URL/api/sendText" \
  -H "Content-Type: application/json" \
  -H "X-Api-Key: $WAHA_API_KEY" \
  -d "$JSON")

SEND_STATUS=$(echo "$SEND_RESP" | tail -n1)
SEND_BODY=$(echo "$SEND_RESP" | head -n-1)

log "Send: HTTP $SEND_STATUS"
log "Response: $SEND_BODY"

if [ "$SEND_STATUS" = "200" ] || [ "$SEND_STATUS" = "201" ]; then
    log "SUCCESS at $TIME_ARG"
    exit 0
else
    log "ERROR: HTTP $SEND_STATUS"
    exit 1
fi
