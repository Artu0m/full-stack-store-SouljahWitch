import os
import httpx
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

app = FastAPI(title="Telegram Notification Service")

TELEGRAM_BOT_TOKEN = os.environ.get("TELEGRAM_BOT_TOKEN")
TELEGRAM_ADMIN_CHAT_ID = os.environ.get("TELEGRAM_ADMIN_CHAT_ID")

if not TELEGRAM_BOT_TOKEN or not TELEGRAM_ADMIN_CHAT_ID:
    raise RuntimeError("Missing TELEGRAM_BOT_TOKEN or TELEGRAM_ADMIN_CHAT_ID env vars")

class OrderNotification(BaseModel):
    orderId: int
    userEmail: str
    totalPrice: int

@app.post("/send_order_notification")
async def send_order_notification(notification: OrderNotification):
    text = (
        f"🛒 *Новый заказ #{notification.orderId}!*\n"
        f"Пользователь: {notification.userEmail}\n"
        f"Сумма: {notification.totalPrice} руб."
    )
    url = f"https://rough-forest-d4d3.artemilcenko748.workers.dev/bot{TELEGRAM_BOT_TOKEN}/sendMessage"
    payload = {
        "chat_id": TELEGRAM_ADMIN_CHAT_ID,
        "text": text,
        "parse_mode": "Markdown"
    }
    async with httpx.AsyncClient(timeout=10) as client:
        resp = await client.post(url, json=payload)
    if resp.status_code != 200:
        raise HTTPException(status_code=502, detail="Telegram API error")
    return {"status": "ok"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
