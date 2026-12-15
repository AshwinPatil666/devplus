#!/bin/bash

# DevPulse Authentication Test Script
# Run this after starting the backend server

echo "🧪 Testing DevPulse Authentication System"
echo "=========================================="
echo ""

API_URL="http://localhost:3000"

# 1. Register
echo "1️⃣ Testing Registration..."
REGISTER_RESPONSE=$(curl -s -X POST "$API_URL/auth/register" \
  -H "Content-Type: application/json" \
  -d '{"email":"test@devpulse.dev","password":"password123"}')

echo "$REGISTER_RESPONSE" | jq .

TOKEN=$(echo "$REGISTER_RESPONSE" | jq -r '.token')
echo "Token: $TOKEN"
echo ""

# 2. Login
echo "2️⃣ Testing Login..."
LOGIN_RESPONSE=$(curl -s -X POST "$API_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"test@devpulse.dev","password":"password123"}')

echo "$LOGIN_RESPONSE" | jq .

TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r '.token')
echo ""

# 3. Get current user (protected route)
echo "3️⃣ Testing Protected Route..."
ME_RESPONSE=$(curl -s -X GET "$API_URL/me" \
  -H "Authorization: Bearer $TOKEN")

echo "$ME_RESPONSE" | jq .
echo ""

# 4. Test duplicate email
echo "4️⃣ Testing Duplicate Email..."
DUP_RESPONSE=$(curl -s -X POST "$API_URL/auth/register" \
  -H "Content-Type: application/json" \
  -d '{"email":"test@devpulse.dev","password":"password123"}')

echo "$DUP_RESPONSE" | jq .
echo ""

# 5. Test wrong password
echo "5️⃣ Testing Wrong Password..."
WRONG_RESPONSE=$(curl -s -X POST "$API_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"test@devpulse.dev","password":"wrongpassword"}')

echo "$WRONG_RESPONSE" | jq .
echo ""

# 6. Test missing token
echo "6️⃣ Testing Missing Token..."
NO_TOKEN_RESPONSE=$(curl -s -X GET "$API_URL/me")

echo "$NO_TOKEN_RESPONSE" | jq .
echo ""

echo "✅ All tests completed!"
