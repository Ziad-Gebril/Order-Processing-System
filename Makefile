pull:
	docker pull ziadgebril/db_ops:latest

pullApp:
	docker pull ziadgebril/db_ops:latest 
	docker pull ziadgebril/app_ops:latest

app:
	docker compose up -d
	docker exec -i DBCont mysql -uroot -proot < DB/backup.sql

up:
	docker compose up -d --build db
	docker exec -i DBCont mysql -uroot -proot < DB/backup.sql

down:
	docker exec DBCont mysqldump -uroot -proot --databases Order_Processing_system > DB/backup.sql
	docker compose down


downClean:
	docker compose down -v

rebuildClean: downClean
	docker compose build --no-cache
	docker compose up -d --build db
	docker compose ps

rebuildCleanApp: downClean
	docker compose build --no-cache
	docker compose up -d
	docker compose ps

backup:
	docker exec DBCont mysqldump -uroot -proot --databases Order_Processing_system > DB/backup.sql


restore:
	docker exec -i DBCont mysql -uroot -proot < DB/backup.sql


SQL:
	docker exec -it DBCont mysql -uroot -proot