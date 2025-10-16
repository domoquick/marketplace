FROM php:8.2-fpm

WORKDIR /var/www/html

RUN apt-get update && apt-get install -y \
 unzip git zip curl libicu-dev libzip-dev libonig-dev libxml2-dev net-tools \
 && docker-php-ext-install intl pdo pdo_mysql opcache zip

# Install composer and symfony CLI for convenience during build (will work if network present)
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
RUN curl -sS https://get.symfony.com/cli/installer | bash || true && \
 mv /root/.symfony*/bin/symfony /usr/local/bin/symfony 2>/dev/null || true

# Copy the (preinstalled) app into the image
COPY . .

# -----------------------------------------------------------------------------
# ⚠️ FIRST RUN: automatic project init (only active if app is empty)
# These lines create a Symfony project at build time if none exists.
# AFTER your first git commit of the real project, comment out these RUN lines
# to avoid accidentally regenerating a skeleton on future builds.
# -----------------------------------------------------------------------------
RUN if [ ! -f composer.json ]; then symfony new --version=6.4 --webapp .; fi || true
RUN if [ -f composer.json ]; then composer install --no-interaction || true; fi

# -----------------------------------------------------------------------------
# After first historization:
#   Edit this file and comment the two RUN lines above to prevent overwriting.
# -----------------------------------------------------------------------------

EXPOSE 9000
CMD ["php-fpm"]
