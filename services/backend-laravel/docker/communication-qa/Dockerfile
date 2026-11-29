ARG QA_BASE_IMAGE
FROM ${QA_BASE_IMAGE}
USER root
WORKDIR /var/www/html
RUN rm -rf app bootstrap config database public resources routes
COPY artisan composer.json composer.lock ./
COPY app ./app
COPY bootstrap ./bootstrap
COPY config ./config
COPY database ./database
COPY public ./public
COPY resources ./resources
COPY routes ./routes
RUN composer dump-autoload --no-dev --no-plugins --no-scripts --optimize \
    && composer check-platform-reqs --no-dev \
    && chown -R www-data:www-data bootstrap/cache storage
COPY docker/communication-qa/fpm.conf /usr/local/etc/php-fpm.d/zzzz-communication-qa.conf
USER www-data
