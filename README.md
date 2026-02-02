# Reminder Bangunin dari Pacar 💕

Script buat ngirim reminder WhatsApp ke pacar supaya bangunin kamu. Dijalanin pake cron setiap hari kerja (Senin-Jumat).

## Jadwal

| WIB (Server) | WITA (Pacar) | Pesan |
|--------------|--------------|------|
| 08:30 | 09:30 | Sweet message dengan emoji 🥺🤍 |
| 08:50 | 09:50 | Sweet message dengan emoji 🙏🫶 |
| 09:00 | 10:00 | Sweet message dengan emoji 🥺💕 |

## Setup

1. **Copy env example**
   ```bash
   cp .env.example .env
   ```

2. **Edit `.env`**
   ```bash
   # Isi sesuai config WAHA kamu
   WAHA_URL="https://your-waha-host.com"
   WAHA_API_KEY="your_api_key_here"
   WAHA_CHATS="628xxxxxxxxxx@c.us"
   ```

3. **Install cron**
   ```bash
   (crontab -l 2>/dev/null | grep -v "reminder-bangunin"; cat /home/agungdh/repo/reminder-bangunin-my-prince/crontab.txt) | crontab -
   ```

4. **Test manual**
   ```bash
   ./send-reminder.sh "08:30"
   ```

## Usage

**Manual test:**
```bash
./send-reminder.sh "08:30"  # Sweet message 08:30
./send-reminder.sh "08:50"  # Sweet message 08:50
./send-reminder.sh "09:00"  # Sweet message 09:00
./send-reminder.sh "test"   # Default: "Anak Tiktok test"
```

**Cek log:**
```bash
tail -f logs/reminder-$(date +%Y%m%d).log
```

**Cek cron:**
```bash
crontab -l | grep reminder
```

## Fitur

- ✅ Auto-send ke WhatsApp via WAHA API
- ✅ Read chat dulu sebelum kirim (biar gak kedetek bot)
- ✅ Delay 1 detik biar lebih natural
- ✅ Logging otomatis ke `logs/reminder-YYYYMMDD.log`
- ✅ Sweet messages dengan emoji
- ✅ Default message: "Anak Tiktok $param"

## Struktur Folder

```
.
├── .env              # WAHA credentials (di-ignore git)
├── .env.example      # Template config
├── .gitignore        # Ignore .env dan logs/
├── send-reminder.sh  # Script utama
├── crontab.txt       # Jadwal cron
├── README.md         # Ini
└── logs/             # Log files (di-ignore git)
    └── reminder-YYYYMMDD.log
```

## WAHA API

Menggunakan WAHA (WhatsApp HTTP API). Endpoint yang dipakai:

- **Read chat:** `POST /api/{session}/chats/{chatId}/messages/read`
- **Send text:** `POST /api/sendText`

## License

MIT — Buat pacar kamu bahagia 🫶
