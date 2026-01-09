# Gunakan image PHP dengan Apache
FROM php:8.1-apache

# Install ekstensi PHP yang mungkin dibutuhkan untuk komunikasi API (curl)
RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev \
    pkg-config \
    libssl-dev \
    && docker-php-ext-install curl

# Set folder kerja ke root apache
WORKDIR /var/www/html

# Copy semua file PHP ke dalam container
COPY . .

# Berikan izin akses folder
RUN chown -R www-data:www-data /var/www/html

# Port default Apache adalah 80
EXPOSE 80