FROM ubuntu:latest

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    ca-certificates \
    curl \
    apache2 \
    apache2-utils \
    libapache2-mod-shib \
    supervisor \
    vim \
    && rm -rf /var/lib/apt/lists/*

# Enable Apache modules
RUN a2enmod ssl \
    && a2enmod headers \
    && a2enmod proxy \
    && a2enmod proxy_http \
    && a2enmod rewrite \
    && a2enmod shib

# Runtime directories
RUN mkdir -p \
    /var/run/apache2 \
    /var/run/shibboleth \
    /var/log/shibboleth \
    /var/cache/shibboleth \
    /etc/supervisor/conf.d

RUN chown -R www-data:www-data \
    /var/log/shibboleth \
    /var/cache/shibboleth

COPY supervisor/shib-apache.conf /etc/supervisor/conf.d/
COPY shibboleth/shibboleth2.xml /etc/shibboleth/
COPY shibboleth/attribute-map.xml /etc/shibboleth/

# patch shib.conf
RUN sed -i '/<Location \/Shibboleth\.sso>/,/<\/Location>/c\<Location /Shibboleth.sso>\n    SetHandler shib\n    Require all granted\n</Location>' /etc/apache2/conf-available/shib.conf

EXPOSE 80 443

CMD ["/usr/bin/supervisord", "-n"]
