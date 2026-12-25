FROM mysql:8.0

COPY ./DB/init.sql /docker-entrypoint-initdb.d/01-init.sql

