# ASE230 Project 2 - Laravel app container
FROM php:8.3-cli

# Install system dependencies needed by Laravel
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
 && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip \
 && rm -rf /var/lib/apt/lists/*
 
RUN curl -sS https://getcomposer.org/installer -o composer-setup.php \
 && php composer-setup.php --install-dir=/usr/local/bin --filename=composer \
 && rm composer-setup.php

# Set working directory
WORKDIR /var/www/html

# Default command: run Laravel dev server
CMD ["bash", "-lc", "php artisan serve --host=0.0.0.0 --port=8000"]