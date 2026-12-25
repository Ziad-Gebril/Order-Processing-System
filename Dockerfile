FROM mysql:8.0

COPY ./DB/init.sql /docker-entrypoint-initdb.d/01-init.sql
#COPY ./DB/test-data.sql /docker-entrypoint-initdb.d/02-test-data.sql
