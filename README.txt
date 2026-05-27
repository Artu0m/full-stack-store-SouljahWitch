## Основные возможности
- Регистрация и вход с JWT-токенами (роли USER и ADMIN)
- Просмотр каталога товаров
- Корзина: добавление, изменение количества, удаление товаров
- Оформление заказа с очисткой корзины
- Личный кабинет пользователя: просмотр своих заказов и их статусов
- Админ-панель: управление товарами (CRUD), заказами (смена статуса, имитация оплаты), пользователями (назначение админов)
- Имитация оплаты: форма с тестовыми данными карты, после "оплаты" статус заказа меняется на PAID
- Уведомления: Telegram-бот для администратора о новых заказах; email-уведомления (через MailHog для разработки) пользователю и админу
- Стиль: минималистичный, стеклянный (glassmorphism) с неоновыми акцентами (настраивается)

## Технологический стек
- **Frontend:** React 18, Vite, Tailwind CSS, React Router, Axios, Framer Motion
- **Backend:** Java 17, Spring Boot 3.2.5, Spring Security, Spring Data JPA, JWT (jjwt), Maven
- **Database:** PostgreSQL 15 (Docker)
- **Web server:** Nginx (alpine)
- **Microservices:** Python (FastAPI) – сервис отправки уведомлений в Telegram
- **Email (dev):** MailHog
- **Payment (test):** YooKassa (test mode) / имитация через эндпоинт(не готова)
- **Инфраструктура:** Docker, Docker Compose

## Быстрый запуск (Docker Compose)
1. Убедитесь, что установлены Docker и Docker Compose.
2. Клонируйте репозиторий:
   ```bash
   git clone https://github.com/Artu0m/souljahwitch-store.git
   cd souljahwitch-store
Данные для входа (по умолчанию)
Администратор	artemilcenko748@gmail.com	123

POSTGRES_DB=soul_store
POSTGRES_USER=soul_user
POSTGRES_PASSWORD=ваш_сложный_пароль
JWT_SECRET=очень_длинная_случайная_строка
TELEGRAM_BOT_TOKEN=8630158735:AAEG3UYNCHfHyZ-A8zPMoAMxj3iYRl9_tIY
TELEGRAM_ADMIN_CHAT_ID=1983267329
SPRING_MAIL_HOST=mailhog
SPRING_MAIL_PORT=1025
ADMIN_EMAIL=admin@souljahwitch.com
Как назначить пользователя администратором
docker exec -it souljah_db psql -U soul_user -d soul_store -c "UPDATE users SET role='ADMIN' WHERE email='нужный_email@example.com';"
Как исправить удаление товаров (если возникает ошибка внешнего ключа)
docker exec -it souljah_db psql -U soul_user -d soul_store -c "ALTER TABLE cart_items DROP CONSTRAINT IF EXISTS cart_items_product_id_fkey;"
docker exec -it souljah_db psql -U soul_user -d soul_store -c "ALTER TABLE cart_items ADD CONSTRAINT cart_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;"

docker exec -it souljah_db psql -U soul_user -d soul_store -c "ALTER TABLE order_items DROP CONSTRAINT IF EXISTS order_items_product_id_fkey;"
docker exec -it souljah_db psql -U soul_user -d soul_store -c "ALTER TABLE order_items ADD CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL;"

Состав контейнеров
Сервис	Назначение	Порты
db	PostgreSQL 15	5432 (внутренний)
backend1, backend2	Spring Boot (балансировка)	8080 (внутренний)
telegram_service	Python-сервис для Telegram-уведомлений	8000
nginx	Раздача статики и проксирование API	80
mailhog	Перехват писем для разработки	1025, 8025 (веб-интерфейс)
🌐 Полезные URL
Магазин: http://localhost

Почтовый ящик (MailHog): http://localhost:8025

API (пример): http://localhost/api/products
