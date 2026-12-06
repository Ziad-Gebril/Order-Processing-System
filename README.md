# Order Processing System – Database

This repository contains the MySQL database setup for the **Order Processing System** project.

The database is containerized using Docker and Docker Compose, allowing anyone to run the same database environment without installing MySQL manually.

## Requirements

- Docker
- Docker Compose
- Make

## Project Structure

```text
Order-Processing-System/
│
├── DB/
│   ├── init.sql
│   ├── test-data.sql
│   └── backup.sql
│
├── Dockerfile
├── docker-compose.yml
├── Makefile
└── README.md
```

## Getting Started

### 1. Clone the Repository

```bash
git clone <repository-url>
cd Order-Processing-System
```

### 2. Pull the Database Image

```bash
make pull
```

This downloads the prebuilt MySQL image from Docker Hub:

`ziadgebril/db_ops:latest`

### 3. Start the Database

```bash
make up
```

Docker Compose starts the MySQL container in the background.

### 4. Access MySQL

The database container is named `DBCont`.

To access the MySQL terminal:

```bash
docker exec -it DBCont mysql -uroot -proot
```

The database name is:

```sql
Order_Processing_system
```

## Makefile Commands

| Command | Description |
|---|---|
| `make pull` | Pulls the latest database image from Docker Hub. |
| `make up` | Starts the containers in the background. |
| `make down` | Stops and removes containers without deleting database data. |
| `make downClean` | Stops and removes containers and database volumes. |
| `make backup` | Exports the database into `DB/backup.sql`. |
| `make restore` | Restores the database from `DB/backup.sql`. |

## Database Persistence

The database uses a Docker named volume:

```yaml
mysql_data:/var/lib/mysql
```

This ensures that database records remain available even after stopping or removing the container.

**Important:** Running `make downClean` permanently deletes the database volume and its stored data.

## Backup and Restore

### Create a Backup

```bash
make backup
```

The database will be exported to:

```text
DB/backup.sql
```

### Restore a Backup

First, start the database:

```bash
make up
```

Then restore:

```bash
make restore
```

The backup contains the database structure and records present when the backup was created.

## Docker Hub

The database image is available at:

**Docker Hub Repository:**  
https://hub.docker.com/r/ziadgebril/db_ops

Pull it manually using:

```bash
docker pull ziadgebril/db_ops:latest
```

## Notes

- The database uses MySQL 8.0.
- The initialization scripts create the database structure and insert initial sample records when a fresh database volume is created.
- Existing database volumes are not reinitialized automatically.
- Database backups should be kept separately from initialization scripts.
- The default root password is intended for local development and testing only.

---
**Order Processing System**  
Database Component