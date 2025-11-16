# Используем базовый образ Debian
FROM debian:latest
# Установка Apache, PHP, PHP-модуль для Apache, PHP-модуль для MySQL и MariaDB
RUN apt-get update && \
 apt-get install -y apache2 php libapache2-mod-php php-mysql mariadb-server supervisor && \
 apt-get clean
# Создание томов для хранения данных базы и логов
VOLUME /var/lib/mysql
VOLUME /var/log
# Добавление WordPress
ADD https://wordpress.org/latest.tar.gz /var/www/html/
# Копирование файлов конфигурации
COPY files/apache2/000-default.conf /etc/apache2/sites-available/000-default.conf
COPY files/apache2/apache2.conf /etc/apache2/apache2.conf
COPY files/php/php.ini /etc/php/8.2/apache2/php.ini
COPY files/mariadb/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
COPY files/supervisor/supervisord.conf /etc/supervisor/supervisord.conf
# Создание директории для сокета MariaDB
RUN mkdir /var/run/mysqld && chown mysql:mysql /var/run/mysqld
# Открытие порта 80 для веб-сервера
EXPOSE 80
# Запуск Supervisor для управления сервисами Apache и MariaDB
CMD ["/usr/bin/supervisord", "-n", "-c", "/etc/supervisor/supervisord.conf"]