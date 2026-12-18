pull:
	docker pull ziadgebril/db_ops:latest


up:
	docker compose up -d

down:
	docker compose down

downClean:
	docker compose down -v


backup:
	docker exec DBCont mysqldump -uroot -proot --databases Order_Processing_system > DB/backup.sql


restore:
	docker exec -i DBCont mysql -uroot -proot < DB/backup.sql


SQL:
	docker exec -it DBCont mysql -uroot -proot