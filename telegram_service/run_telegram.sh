#!/bin/bash
cd "$(dirname "$0")"
export TELEGRAM_BOT_TOKEN="8630158735:AAEG3UYNCHfHyZ-A8zPMoAMxj3iYRl9_tIY"
export TELEGRAM_ADMIN_CHAT_ID="1983267329"
source venv/Scripts/activate 2>/dev/null || source venv/bin/activate
python main.py
