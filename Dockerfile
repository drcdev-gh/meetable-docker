FROM composer:2 AS composer-build

WORKDIR /build
RUN git clone https://github.com/aaronpk/Meetable.git .
RUN composer install --no-dev --ignore-platform-reqs --optimize-autoloader --no-interaction --no-progress

FROM alpine:3.20
ARG phpv=82

RUN apk add --no-cache \
    nginx \
    php${phpv} \
    php${phpv}-bcmath \
    php${phpv}-common \
    php${phpv}-curl \
    php${phpv}-dom \
    php${phpv}-fileinfo \
    php${phpv}-fpm \
    php${phpv}-iconv \
    php${phpv}-mbstring \
    php${phpv}-pcntl \
    php${phpv}-pdo \
    php${phpv}-pdo_mysql \
    php${phpv}-pdo_pgsql \
    php${phpv}-pdo_sqlite \
    php${phpv}-pecl-imagick \
    php${phpv}-pecl-redis \
    php${phpv}-phar \
    php${phpv}-simplexml \
    php${phpv}-tokenizer \
    php${phpv}-xml \
    php${phpv}-xmlwriter \
    supervisor \
    bash \
    git \
    gettext

COPY --link --from=composer-build --chown=meetable:meetable /build /var/www/meetable

COPY ./nginx.conf /etc/nginx/nginx.conf
COPY ./www.conf /etc/php82/php-fpm.d/www.conf
COPY ./supervisord.conf /etc/supervisord.conf

WORKDIR /var/www/meetable
VOLUME /var/www/meetable/storage

COPY .env.template /var/www/meetable/.env.template
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

RUN chown -R nginx:nginx /var/www/meetable

RUN chgrp -R nginx /run /var/lib  && \
    chmod -R g+w /run /var/lib && \
    chown -R nginx /var/www/meetable/storage

ENV APP_BASE_PATH=/var/www/meetable
EXPOSE 8000

USER nginx:nginx

ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/bin/supervisord"]
