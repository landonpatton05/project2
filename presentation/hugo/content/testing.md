---
title: "Testing the API"
draft: false
---

To test the REST API, I use a shell script named `curl_tests.sh` in the `code/tests` directory. It runs a sequence of `curl` commands against the Laravel API running in Docker.

---

## Starting the Containers

Before running the tests, I start the containers from the `code` directory:
cd code
docker compose up -d

Then I run the database migrations inside the app container:
docker compose exec app php artisan migrate --force

## Running the Test Script
From the code directory:
./tests/curl_tests.sh
The script prints out each step and shows the JSON responses.

## What the Script Does
The script performs the following steps:

Registers a new user with a random username, such as alice20217.

Logs in with that username and password and reads the returned bearer token.

Creates an item using the bearer token.

Lists all items and shows the newly created item.

Gets the item by ID to confirm it was stored correctly.

Updates the item (changes title, description, and price).

Searches for items using a query string to find the updated item.

Deletes the item.

Attempts to create an item with an invalid token and prints the HTTP status code (401 or 403) to show that protection is working.

At the end, the script prints: "All tests completed successfully" if all steps succeed.

## Output
Here is a shortened example of the output:

=== Register new user: alice20217 ===
{"id":2}

=== Login as alice20217 ===
{"token":"2|DIUmNQG41jLhtHn5nBWDcJxcIXwcaYFMpZgNG08Kfce9838a"}

=== Create item ===
{"id":1}

=== List all items ===
[ { "id": 1, "owner_id": 2, "title": "Test Item", ... } ]

=== Update item ===
{"message":"updated"}

=== Search items (q=Updated) ===
[ { "id": 1, "title": "Updated Item", ... } ]

=== Delete item ===
{"message":"deleted"}

=== Protected endpoint with invalid token ===
HTTP status (expected 401 or 403): 401

All tests completed successfully