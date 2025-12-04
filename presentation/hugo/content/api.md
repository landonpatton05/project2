---
title: "API Endpoints"
draft: false
---

This project exposes a JSON REST API under the `/api` prefix.

Base URL (when running locally):
http://127.0.0.1:8000/api

**Authentication**
Register – POST /users
Registers a new user account.

Request JSON:

{
  "username": "alice",
  "password": "secret123"
}

Response JSON (example):

{
  "id": 1
}

**Login** – POST /login
Logs in an existing user and returns a bearer token.

Request JSON:

{
  "username": "alice",
  "password": "secret123"
}
Response JSON (example):

{
  "token": "2|DIUmNQG41jLhtHn5nBWDcJxcIXwcaYFMpZgNG08Kfce9838a"
}

After login, the client must include this token in the Authorization header on protected endpoints:

Authorization: Bearer <token>

**Item Endpoints**
Most item endpoints require a valid bearer token in the header:

Authorization: Bearer <token>

Some read-only endpoints may be public (like listing and searching items).

**List Items** – GET /items
Returns a list of all items.

Example response:

[
  {
    "id": 1,
    "owner_id": 2,
    "title": "Test Item",
    "description": "from curl",
    "price": "5.50",
    "created_at": "2025-12-04T03:19:43.000000Z",
    "owner": "alice20217"
  }
]

**Get Single Item** – GET /items/{id}
Returns one item by its ID.

Example:

GET /api/items/1

Example response:

{
  "id": 1,
  "owner_id": 2,
  "title": "Test Item",
  "description": "from curl",
  "price": "5.50",
  "created_at": "2025-12-04T03:19:43.000000Z",
  "owner": "alice20217"
}

**Create Item** – POST /items (protected)
Creates a new item for the authenticated user.

Headers:

Authorization: Bearer <token>
Content-Type: application/json

Request JSON:

{
  "title": "Test Item",
  "description": "from curl",
  "price": 5.50
}

Response JSON (example):

{
  "id": 1
}

**Update Item** – PUT /items/{id} (protected)
Updates an existing item that belongs to the authenticated user.

Headers:

Authorization: Bearer <token>
Content-Type: application/json

Request JSON:

{
  "title": "Updated Item",
  "description": "new desc",
  "price": 10.00
}

Example response:

{
  "message": "updated"
}

**Delete Item** – DELETE /items/{id} (protected)
Deletes an existing item that belongs to the authenticated user.

Headers:

Authorization: Bearer <token>

Example response:

{
  "message": "deleted"
}

**Search Items** – GET /items/search?q=Updated
Searches for items by a query string in the title or description.

Example:

GET /api/items/search?q=Updated

Example response:

[
  {
    "id": 1,
    "owner_id": 2,
    "title": "Updated Item",
    "description": "new desc",
    "price": "10.00",
    "created_at": "2025-12-04T03:19:43.000000Z",
    "owner": "alice20217"
  }
]

**Error Responses**
Common error cases:

401 / 403 – missing or invalid bearer token.

404 – item or endpoint not found.

422 – invalid input (validation failed).

The API responds with JSON error messages in these cases.