---
title: "Docker Setup"
draft: false
---

For this project, I run the Laravel API and MySQL database inside Docker containers using `docker-compose`.

The `docker-compose.yml` file is stored in the `code` directory of the project.

---

## Services

### App Service (`app`)

- Runs PHP 8.3 and Laravel.
- Mounts the `laravel-app` source code into the container.
- Exposes port **8000** on the host.

Environment variables (inside the container) point Laravel to the MySQL container:

- `DB_HOST = db`
- `DB_DATABASE = project2`
- `DB_USERNAME = root`
- `DB_PASSWORD = rootpass`

### Database Service (`db`)

- Uses the official `mysql:8.0` image.
- Sets `MYSQL_ROOT_PASSWORD` and `MYSQL_DATABASE`.
- Exposes port **3307** on the host mapped to **3306** inside the container.
- Uses a named volume called `db_data` to persist database files.

---

## Basic Docker Commands

From the `code` directory:

### Build and Start Containers

cd code
docker compose up -d
This will:

Start the MySQL container (project2_db).

Start the Laravel app container (project2_app).

Run Laravel Migrations in the Container
docker compose exec app php artisan migrate --force
This command runs all Laravel migrations inside the app container, creating tables in the MySQL database running in the db container.

Check Running Containers
docker compose ps
You should see both project2_app and project2_db listed as "Up".

Stop Containers
docker compose down

To also remove volumes (and wipe the database) during development:
docker compose down -v

Accessing the API
When the containers are running, the API is available at:
http://127.0.0.1:8000/api
All of the curl tests and the HTML client use this base URL.