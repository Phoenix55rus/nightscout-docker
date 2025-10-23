# Nightscout CGM Remote Monitor

Полнофункциональный сервер Nightscout для мониторинга показателей глюкозы в крови с поддержкой Docker, Nginx и автоматическими SSL сертификатами Let's Encrypt.

## ⚠️ ВАЖНО: Безопасность

**Перед началом установки:**
- 🔐 **Измените `MONGO_ROOT_USER`** в файле `nightscout.env` - стандартное имя `nightDBadmin` небезопасно!
- 🔑 **Используйте сильные уникальные пароли** для всех параметров (минимум 16 символов)
- 🚫 **Никогда не используйте примеры паролей** из документации на реальном сервере
- 📝 **Сохраните пароли в надежном месте** (менеджер паролей)

## 🩺 Что такое Nightscout?

Nightscout (CGM in the Cloud) — это открытая платформа для удаленного мониторинга данных с систем непрерывного мониторинга глюкозы (CGM). Позволяет диабетикам и их близким отслеживать показатели глюкозы в режиме реального времени через веб-интерфейс.

## ✨ Возможности

- 📊 Веб-интерфейс с графиками глюкозы в реальном времени
- 🔔 Настраиваемые уведомления о высоких/низких значениях
- 📱 Поддержка мобильных приложений (xDrip+, Spike, Loop и др.)
- 🔐 Защищенное HTTPS соединение с автоматическим обновлением сертификатов
- 🐳 Простое развертывание через Docker Compose
- 💾 Автоматическое резервное копирование данных

## 📋 Требования

- VPS/сервер с Ubuntu 20.04+ (минимум 1GB RAM, 10GB диск)
- Docker и Docker Compose
- Доменное имя с настроенной DNS записью типа A
- Порты 80 и 443 открыты в файрволе

## 🚀 Быстрая установка

### 1. Установите Docker

### Смена API Secret

```bash
# Обновите систему
sudo apt update && sudo apt upgrade -y

# Установите Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Установите Docker Compose
sudo apt install docker-compose-plugin -y

# Добавьте пользователя в группу docker
sudo usermod -aG docker $USER
newgrp docker

# Проверьте установку
docker --version
docker compose version
```

### 2. Клонируйте репозиторий

```bash
git clone https://github.com/Phoenix55rus/nightscout-docker.git
cd nightscout-docker
```

### 3. Настройте переменные окружения

```bash
# Скопируйте шаблон
cp .env.example nightscout.env

# Отредактируйте файл
nano nightscout.env
```

**Обязательные параметры для изменения:**

```bash
# ВАЖНО: Измените имя пользователя MongoDB! nightDBadmin - небезопасно!
MONGO_ROOT_USER=your_unique_username

# Замените на СИЛЬНЫЙ пароль (минимум 16 символов)
MONGO_ROOT_PASSWORD=YOUR_STRONG_MONGO_PASSWORD_16_CHARS_MIN

# Используйте то же имя пользователя и пароль что указали выше
MONGODB_URI=mongodb://your_unique_username:YOUR_STRONG_MONGO_PASSWORD_16_CHARS_MIN@mongo:27017/nightscout?authSource=admin

# API Secret для подключения устройств (минимум 12 символов, без спецсимволов)
API_SECRET=your-unique-api-secret-12-chars-min

# Ваш домен
```

**Пример безопасных значений:**
```bash
MONGO_ROOT_USER=ns_admin_2025
MONGO_ROOT_PASSWORD=Xy9#mK2$pL8@qR5vN3wT
MONGODB_URI=mongodb://ns_admin_2025:Xy9#mK2$pL8@qR5vN3wT@mongo:27017/nightscout?authSource=admin
API_SECRET=mySecretKey2025XYZ
```

**⚠️ Генерация безопасных паролей:**
```bash
# Для MongoDB пароля (20 символов)
openssl rand -base64 20

# Для API Secret (16 символов, только буквы и цифры)
tr -dc A-Za-z0-9 </dev/urandom | head -c 16; echo
```

**Рекомендуемые настройки для России/Европы:**

```bash
TZ=Europe/Moscow
DISPLAY_UNITS=mmol/L
LANGUAGE=ru
```

### 4. Настройте Nginx

```bash
# Отредактируйте nginx.conf
nano nginx.conf

# Используйте поиск и замену: Ctrl+\ в nano
```

### 5. Получите SSL сертификат

```bash
# Отредактируйте скрипт
nano init-letsencrypt.sh

# Измените:
# - domains=() на ваш домен
# - email="" на ваш email

# Сделайте скрипт исполняемым
chmod +x init-letsencrypt.sh

# Запустите получение сертификата
./init-letsencrypt.sh
```

### 6. Запустите Nightscout

```bash
docker compose up -d
```

### 7. Проверьте работу

```bash
# Проверьте статус контейнеров
docker compose ps

# Все контейнеры должны быть в статусе "Up"

# Проверьте логи
docker compose logs nightscout

# Откройте в браузере
https://ваш-домен.ru
```

## 📱 Подключение xDrip+ (Android)

1. Откройте xDrip+ → **Settings** → **Cloud Upload** → **Nightscout Sync (REST-API)**

2. Введите параметры:
   - **Base URL**: `https://ваш-домен.ru` (без слеша в конце!)
   - **API Secret**: ваш `API_SECRET` из `nightscout.env`

3. Включите опции:
   - ✅ **Enable Nightscout Sync**
   - ✅ **Upload Sensor Data**
   - ✅ **Upload Treatments** (опционально)

4. Нажмите **Upload Now** для проверки

5. Проверьте статус: **System Status** → раздел "Nightscout"

## 🔧 Управление сервером

### Просмотр логов

```bash
# Все логи
docker compose logs -f

# Логи Nightscout
docker compose logs -f nightscout

# Логи Nginx
docker compose logs -f nginx

# Последние 50 строк
docker compose logs --tail=50 nightscout
```

### Перезапуск

```bash
# Перезапустить все контейнеры
docker compose restart

# Перезапустить только Nightscout
docker compose restart nightscout
```

### Остановка и запуск

```bash
# Остановить
docker compose down

# Запустить
docker compose up -d
```

### Обновление Nightscout

```bash
# Остановите контейнеры
docker compose down

# Загрузите новые образы
docker compose pull

# Запустите с новыми версиями
docker compose up -d
```

## 💾 Резервное копирование

### Создание бэкапа MongoDB

```bash
# Создайте директорию для бэкапов
mkdir -p ~/backups

# Создайте бэкап
docker exec nightscout-mongo mongodump \
  -u nightDBadmin \
  -p "ВАШ_ПАРОЛЬ" \
  --authenticationDatabase admin \
  --db nightscout \
  --out /tmp/backup

# Скопируйте из контейнера
docker cp nightscout-mongo:/tmp/backup ~/backups/nightscout-$(date +%Y%m%d-%H%M%S)

# Сожмите архив
cd ~/backups
tar -czf nightscout-$(date +%Y%m%d-%H%M%S).tar.gz nightscout-*
```

### Восстановление из бэкапа

```bash
# Распакуйте архив
tar -xzf nightscout-YYYYMMDD-HHMMSS.tar.gz

# Скопируйте в контейнер
docker cp nightscout-YYYYMMDD-HHMMSS nightscout-mongo:/tmp/restore

# Восстановите данные
docker exec nightscout-mongo mongorestore \
  -u nightDBadmin \
  -p "ВАШ_ПАРОЛЬ" \
  --authenticationDatabase admin \
  --db nightscout \
  /tmp/restore/nightscout
```

### Автоматические бэкапы через cron

```bash
# Создайте скрипт бэкапа
nano ~/backup-nightscout.sh
```

Содержимое скрипта:
```bash
#!/bin/bash
BACKUP_DIR=~/backups
DATE=$(date +%Y%m%d-%H%M%S)
MONGO_PASSWORD="ВАШ_ПАРОЛЬ"

# Создайте бэкап
docker exec nightscout-mongo mongodump \
  -u nightDBadmin \
  -p "$MONGO_PASSWORD" \
  --authenticationDatabase admin \
  --db nightscout \
  --out /tmp/backup

# Скопируйте и сожмите
docker cp nightscout-mongo:/tmp/backup $BACKUP_DIR/nightscout-$DATE
cd $BACKUP_DIR
tar -czf nightscout-$DATE.tar.gz nightscout-$DATE
rm -rf nightscout-$DATE

# Удалите бэкапы старше 30 дней
find $BACKUP_DIR -name "nightscout-*.tar.gz" -mtime +30 -delete
```

```bash
# Сделайте скрипт исполняемым
chmod +x ~/backup-nightscout.sh

# Добавьте в crontab (каждый день в 3:00)
crontab -e

# Добавьте строку:
0 3 * * * /home/ваш-пользователь/backup-nightscout.sh
```

## 🔐 Безопасность

### Рекомендации:

1. **Используйте сильные уникальные пароли** (минимум 16 символов)
   - ⚠️ **НЕ используйте `nightDBadmin`** как имя пользователя MongoDB - это небезопасно!
   - Создайте уникальное имя пользователя (например: `ns_admin_2025`, `dbuser_yourname`)
   - Используйте генератор паролей или команды выше
   
2. **Регулярно обновляйте** Docker образы
   ```bash
   docker compose pull
   docker compose up -d
   ```
   
3. **Настройте файрвол** (UFW):
   ```bash
   sudo ufw allow 22/tcp
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp
   sudo ufw enable
   ```
   
4. **Делайте бэкапы** данных регулярно (см. раздел "Резервное копирование")

5. **Не делитесь** API_SECRET публично

6. **Мониторьте логи** на подозрительную активность:
   ```bash
   docker compose logs -f nginx | grep -v "GET /api/v1/status"
   ```

### Смена пользователя и пароля MongoDB

⚠️ **КРИТИЧНО:** Если вы использовали стандартного пользователя `nightDBadmin`, смените его:

```bash
# 1. Остановите контейнеры
docker compose down

# 2. Удалите данные MongoDB (будьте осторожны!)
sudo rm -rf mongo-data/

# 3. Отредактируйте nightscout.env
nano nightscout.env

# Измените:
MONGO_ROOT_USER=your_new_unique_username
MONGO_ROOT_PASSWORD=your_new_strong_password
MONGODB_URI=mongodb://your_new_unique_username:your_new_strong_password@mongo:27017/nightscout?authSource=admin

# 4. Перезапустите
docker compose up -d

# 5. Восстановите данные из бэкапа (если был)
```

```bash
# Отредактируйте nightscout.env
nano nightscout.env

# Измените API_SECRET на новый

# Перезапустите
docker compose restart nightscout

# Обновите настройки в xDrip+ и других приложениях
```

## 📊 Мониторинг данных в MongoDB

```bash
# Подключитесь к MongoDB
docker exec -it nightscout-mongo mongosh \
  -u nightDBadmin \
  -p "ВАШ_ПАРОЛЬ" \
  --authenticationDatabase admin

# В консоли MongoDB:
use nightscout

# Посчитайте записи
db.entries.countDocuments()

# Посмотрите последние 10 записей
db.entries.find().sort({date: -1}).limit(10).pretty()

# Выйти
exit
```

## 🐛 Устранение неполадок

### Контейнеры не запускаются

```bash
# Проверьте логи
docker compose logs

# Проверьте порты (80 и 443 должны быть свободны)
sudo ss -tulpn | grep -E ':80|:443'

# Освободите порт если занят
sudo systemctl stop nginx  # если установлен системный nginx
```

### Данные не загружаются с xDrip+

1. Проверьте настройки в xDrip+:
   - Enter this URL in xDrip -> Cloud Upload -> Nightscout Sync (REST-API) -> Base URL: https://123@4321.ru/api/v1/ где 123 ваш ключ 4321 - адрес сервера
   - URL без `/` в конце
   - Правильный API Secret
   - Включен "Enable Nightscout Sync"

2. Проверьте логи на сервере:
   ```bash
   docker compose logs -f nightscout | grep -i POST
   ```

3. Проверьте API:
   ```bash
   curl https://ваш-домен.ru/api/v1/status
   ```

### SSL сертификат не получается

1. Убедитесь, что домен указывает на ваш сервер:
   ```bash
   dig ваш-домен.ru
   ```

2. Проверьте, что порты 80 и 443 открыты:
   ```bash
   sudo ufw status
   ```

3. Попробуйте получить сертификат вручную:
   ```bash
   docker compose down
   ./init-letsencrypt.sh
   docker compose up -d
   ```

### График пустой

1. Проверьте данные в MongoDB (см. раздел "Мониторинг данных")

2. Проверьте временную зону в `nightscout.env`:
   ```bash
   TZ=Europe/Moscow
   ```

3. Проверьте единицы измерения:
   ```bash
   DISPLAY_UNITS=mmol/L  # или mg/dl
   ```

## 📖 Дополнительные ресурсы

- [Официальная документация Nightscout](http://nightscout.github.io/)
- [Nightscout на GitHub](https://github.com/nightscout/cgm-remote-monitor)
- [Сообщество на Facebook](https://www.facebook.com/groups/cgminthecloud/)
- [xDrip+ документация](https://xdrip.readthedocs.io/)

## 🤝 Поддержка проекта

Если этот проект помог вам или вашим близким управлять диабетом, подумайте о поддержке:

- ⭐ Поставьте звезду на GitHub
- 🐛 Сообщайте о проблемах через Issues
- 🔧 Создавайте Pull Request с улучшениями
- 💬 Делитесь опытом в сообществе

## 📝 Лицензия

Этот проект распространяется под лицензией MIT. См. файл `LICENSE` для подробностей.

## ⚠️ Отказ от ответственности

Nightscout не является медицинским устройством. Все решения о лечении должны приниматься только после консультации с квалифицированным медицинским специалистом.

---

**Сделано с ❤️ для диабетического сообщества**

*Если у вас возникли вопросы, создайте Issue на GitHub или обратитесь к сообществу Nightscout.*