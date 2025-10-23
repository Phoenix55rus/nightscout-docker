#!/bin/bash

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# НАСТРОЙКИ - ИЗМЕНИТЕ ЭТИ ЗНАЧЕНИЯ!
domains=(your-domain.com)  # Замените на ваш домен
email="your-email@example.com"  # Замените на ваш email
staging=0  # Установите 1 для тестирования (чтобы не исчерпать лимиты Let's Encrypt)

# Проверка настроек
if [ "${domains[0]}" = "your-domain.com" ]; then
    echo -e "${RED}ОШИБКА: Вы не изменили домен в скрипте!${NC}"
    echo "Отредактируйте init-letsencrypt.sh и укажите ваш домен"
    exit 1
fi

if [ "$email" = "your-email@example.com" ]; then
    echo -e "${RED}ОШИБКА: Вы не изменили email в скрипте!${NC}"
    echo "Отредактируйте init-letsencrypt.sh и укажите ваш email"
    exit 1
fi

echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   Let's Encrypt SSL Certificate       ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}Домен:${NC} ${domains[0]}"
echo -e "${YELLOW}Email:${NC} $email"
echo ""

# Создание директорий
echo -e "${YELLOW}Создаем директории для Certbot...${NC}"
mkdir -p data/certbot/conf
mkdir -p data/certbot/www

# Запуск NGINX
echo -e "${YELLOW}Запускаем NGINX...${NC}"
docker compose up -d nginx

echo -e "${YELLOW}Ждем 5 секунд для запуска NGINX...${NC}"
sleep 5

# Проверка доступности домена
echo -e "${YELLOW}Проверяем доступность домена...${NC}"
if curl -s -o /dev/null -w "%{http_code}" "http://${domains[0]}/.well-known/acme-challenge/test" | grep -q "404\|301"; then
    echo -e "${GREEN}✓ Домен доступен${NC}"
else
    echo -e "${RED}⚠ Домен может быть недоступен${NC}"
    echo "Проверьте DNS настройки"
    read -p "Продолжить? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Параметры для staging (тестовый режим)
staging_arg=""
if [ $staging != "0" ]; then
    staging_arg="--staging"
    echo -e "${YELLOW}⚠ Используется ТЕСТОВЫЙ режим Let's Encrypt${NC}"
fi

# Получение сертификата
echo -e "${YELLOW}Получаем SSL-сертификат...${NC}"
docker compose run --rm certbot certonly --webroot \
  --webroot-path=/var/www/certbot \
  --email "$email" \
  --agree-tos \
  --no-eff-email \
  $staging_arg \
  -d "${domains[0]}"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ SSL сертификат получен успешно!${NC}"
else
    echo -e "${RED}✗ Ошибка получения сертификата${NC}"
    echo "Проверьте:"
    echo "  - DNS запись указывает на этот сервер"
    echo "  - Порты 80 и 443 открыты"
    echo "  - Домен доступен извне"
    exit 1
fi

# Перезапуск NGINX
echo -e "${YELLOW}Перезапускаем NGINX с сертификатами...${NC}"
docker compose restart nginx

# Запуск всех сервисов
echo -e "${YELLOW}Запускаем все сервисы...${NC}"
docker compose up -d

echo ""
echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║         Готово! 🎉                    ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Ваш Nightscout доступен:${NC} https://${domains[0]}"
echo ""