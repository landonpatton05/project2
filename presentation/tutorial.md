---
marp: true
theme: default
paginate: true
title: "ASE 230 – Project 2 Tutorial"
author: "Your Name"
---

# ASE 230 – Project 2 Tutorial
Dockerized Laravel REST API with MySQL and Hugo Documentation

This presentation explains the steps I followed to complete Project 2.

---

# Project Setup

I created a main folder named `project2` and added a `code` directory inside it.  
All required project files are stored inside the `code` directory.

Tools used:
- Windows 11 with WSL2
- Docker Desktop
- VS Code (WSL)
- Laravel
- Hugo
- Marp CLI

---

# Creating the Laravel Application

Inside the `code` directory:

laravel new laravel-app

I verified installation using:

php artisan --version

This created my base Laravel API application.

---

# Docker Environment

Inside `code`, I created a `docker-compose.yml` file with:

- app service (Laravel/PHP container)
- db service (MySQL 8)

I launched the environment using:

docker compose up -d

Both containers were confirmed running with `docker compose ps`.

---

# Laravel Environment Configuration

I updated `.env` inside `laravel-app`:

DB_CONNECTION=mysql  
DB_HOST=db  
DB_PORT=3306  
DB_DATABASE=project2  
DB_USERNAME=root  
DB_PASSWORD=rootpass  

Then I refreshed configuration:

docker compose exec app php artisan config:clear

---

# Database Migrations

I ran migrations inside the app container:

docker compose exec app php artisan migrate --force

This created the required tables including users, items, and personal access tokens.

---

# Models, Controllers, and Routes

I created the User and Item models.

I created API controllers: UserController and ItemController.

The API includes:
- User registration
- Login returning a Sanctum token
- Item creation, listing, searching, updating, and deleting

Protected routes require a bearer token.

---

# API Functionality Summary

User registration stores a username and hashed password.

Login validates credentials and generates a token.

Items include title, description, price, and owner_id.

Search uses a query string parameter.

Protected actions require Authorization: Bearer <token>.

---

# Test Script

Inside `code/tests/`, I created `curl_tests.sh`.

The script performs:
1. User registration  
2. Login and token extraction  
3. Item creation  
4. Item listing  
5. Item lookup by ID  
6. Item update  
7. Item search  
8. Item deletion  
9. Invalid token test  

Run the test script with:

./tests/curl_tests.sh

---

# Hugo Documentation Site

I created the Hugo site inside `presentation/hugo`.

I added pages:
- api.md
- docker.md
- database.md
- testing.md

I built the static site using:

hugo

I copied the generated files into `code/docs` to meet rubric requirements.

---

# Packaging the Project

The rubric requires a zip file stored inside the `code` directory.

From the project root:

zip -r code/project2-code.zip code/laravel-app code/tests code/docker-compose.yml code/docs

---

# GitHub Submission

I committed and pushed all project files:

git add .  
git commit -m "Complete Project 2"  
git push  

My repository now contains:
- Laravel app
- Docker setup
- curl tests
- Hugo documentation
- Required zip file

---

# Summary

This project demonstrated:

- Running Laravel inside Docker  
- Creating a REST API  
- Token-based authentication using Sanctum  
- Using MySQL migrations and schema  
- Testing with a shell script  
- Building a documentation website with Hugo  
- Packaging the project according to the rubric  

All rubric requirements have been completed.

---
