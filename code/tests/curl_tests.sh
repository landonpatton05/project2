#!/usr/bin/env bash
set -e

BASE_URL="http://127.0.0.1:8000/api"

# random username so we can run tests multiple times
RANDOM_SUFFIX=$RANDOM
USERNAME="alice${RANDOM_SUFFIX}"
PASSWORD="secret123"

echo "=== ASE230 Project 2 - curl API tests ==="
echo "Using username: ${USERNAME}"
echo

# 1) Register new user
echo "=== Register new user: ${USERNAME} ==="
REGISTER_RESPONSE=$(curl -s -w "\n%{http_code}" "${BASE_URL}/users" \
  -X POST \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"${USERNAME}\",\"password\":\"${PASSWORD}\"}")

REGISTER_BODY=$(echo "$REGISTER_RESPONSE" | head -n1)
REGISTER_STATUS=$(echo "$REGISTER_RESPONSE" | tail -n1)

echo "$REGISTER_BODY"

if [ "$REGISTER_STATUS" -ne 201 ] && [ "$REGISTER_STATUS" -ne 200 ]; then
  echo "Register failed with HTTP status ${REGISTER_STATUS}"
  exit 1
fi

USER_ID=$(echo "$REGISTER_BODY" | jq -r '.id // empty')
if [ -z "$USER_ID" ]; then
  echo "Could not parse user id from register response."
  exit 1
fi

# 2) Login and get token
echo "=== Login as ${USERNAME} ==="
LOGIN_RESPONSE=$(curl -s -w "\n%{http_code}" "${BASE_URL}/login" \
  -X POST \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"${USERNAME}\",\"password\":\"${PASSWORD}\"}")

LOGIN_BODY=$(echo "$LOGIN_RESPONSE" | head -n1)
LOGIN_STATUS=$(echo "$LOGIN_RESPONSE" | tail -n1)

echo "$LOGIN_BODY"

if [ "$LOGIN_STATUS" -ne 200 ]; then
  echo "Login failed with HTTP status ${LOGIN_STATUS}"
  exit 1
fi

TOKEN=$(echo "$LOGIN_BODY" | jq -r '.token // empty')

if [ -z "$TOKEN" ] || [ "$TOKEN" = "null" ]; then
  echo "Login failed. Token is null."
  exit 1
fi

echo "TOKEN: $TOKEN"

# 3) Create item
echo "=== Create item ==="
CREATE_RESPONSE=$(curl -s -w "\n%{http_code}" "${BASE_URL}/items" \
  -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${TOKEN}" \
  -d '{"title":"Test Item","description":"from curl","price":5.50}')

CREATE_BODY=$(echo "$CREATE_RESPONSE" | head -n1)
CREATE_STATUS=$(echo "$CREATE_RESPONSE" | tail -n1)

echo "$CREATE_BODY"

if [ "$CREATE_STATUS" -ne 201 ] && [ "$CREATE_STATUS" -ne 200 ]; then
  echo "Create item failed with HTTP status ${CREATE_STATUS}"
  exit 1
fi

ITEM_ID=$(echo "$CREATE_BODY" | jq -r '.id // empty')

if [ -z "$ITEM_ID" ]; then
  echo "Could not parse item id from create response."
  exit 1
fi

echo "ITEM_ID: $ITEM_ID"

# 4) List all items
echo "=== List all items ==="
curl -s "${BASE_URL}/items" | jq

# 5) Get item by ID
echo "=== Get item by ID ==="
curl -s "${BASE_URL}/items/${ITEM_ID}" | jq

# 6) Update item
echo "=== Update item ==="
UPDATE_RESPONSE=$(curl -s -w "\n%{http_code}" "${BASE_URL}/items/${ITEM_ID}" \
  -X PUT \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${TOKEN}" \
  -d '{"title":"Updated Item","description":"new desc","price":10.00}')

UPDATE_BODY=$(echo "$UPDATE_RESPONSE" | head -n1)
UPDATE_STATUS=$(echo "$UPDATE_RESPONSE" | tail -n1)

echo "$UPDATE_BODY"

if [ "$UPDATE_STATUS" -ne 200 ]; then
  echo "Update item failed with HTTP status ${UPDATE_STATUS}"
  exit 1
fi

# 7) Search items
echo "=== Search items (q=Updated) ==="
curl -s "${BASE_URL}/items/search?q=Updated" | jq

# 8) Delete item
echo "=== Delete item ==="
DELETE_RESPONSE=$(curl -s -w "\n%{http_code}" "${BASE_URL}/items/${ITEM_ID}" \
  -X DELETE \
  -H "Authorization: Bearer ${TOKEN}")

DELETE_BODY=$(echo "$DELETE_RESPONSE" | head -n1)
DELETE_STATUS=$(echo "$DELETE_RESPONSE" | tail -n1)

echo "$DELETE_BODY"

if [ "$DELETE_STATUS" -ne 200 ]; then
  echo "Delete item failed with HTTP status ${DELETE_STATUS}"
  exit 1
fi

# 9) Protected endpoint with invalid token
echo "=== Protected endpoint with invalid token ==="
PROTECTED_STATUS=$(curl -s -o /tmp/protected_invalid_token_body.txt -w "%{http_code}" \
  "${BASE_URL}/items" \
  -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer INVALID_TOKEN" \
  -d '{"title":"Should Fail","description":"bad token","price":1.00"}')

echo "HTTP status (expected 401 or 403): ${PROTECTED_STATUS}"
echo
echo "All tests completed successfully"