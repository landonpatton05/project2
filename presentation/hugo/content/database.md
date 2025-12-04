---
title: "Database Schema"
draft: false
---

The application uses a MySQL 8 database named `project2`. The schema is managed with Laravel migrations.

---

## Users Table

The `users` table stores login accounts:

- `id` – integer, primary key, auto-increment.
- `username` – string, unique, used to log in.
- `password` – string, hashed password.
- `created_at` – timestamp.
- `updated_at` – timestamp.

Passwords are stored using Laravel's hashing functions (bcrypt).

---

## Items Table

The `items` table stores items owned by users:

- `id` – integer, primary key, auto-increment.
- `owner_id` – integer, foreign key to `users.id`.
- `title` – string, short title.
- `description` – text, description of the item.
- `price` – decimal field representing the item price.
- `created_at` – timestamp.
- `updated_at` – timestamp.

Each item belongs to exactly one user (its owner).

---

## Personal Access Tokens

Laravel Sanctum uses a `personal_access_tokens` table to store tokens:

- `id` – primary key.
- `tokenable_id`, `tokenable_type` – polymorphic relation to the user.
- `name` – token name.
- `token` – hashed token value.
- `created_at`, `updated_at`.

These tokens are returned by the `/login` endpoint and used as bearer tokens for protected API routes.

---

## Creating the Schema with Migrations

After the Docker containers are running, I run migrations inside the app container:

cd code
docker compose up -d
docker compose exec app php artisan migrate --force
This creates all the necessary tables inside the MySQL database running in the db container.