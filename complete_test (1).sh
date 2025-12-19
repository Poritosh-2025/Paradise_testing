#!/bin/bash

# ============================================================================
# PARADISE TRAVEL - COMPLETE TEST COMMANDS
# ============================================================================
# Run these commands step by step to test your integrated project
# ============================================================================

# ====================
# STEP 0: SET VARIABLES
# ====================

# Set these variables first (change as needed)
DJANGO_URL="http://127.0.0.1:8000"
FASTAPI_URL="http://127.0.0.1:8001"

# Test user credentials (use existing user or create new one)
TEST_EMAIL="test@paradise.com"
TEST_PASSWORD="TestPass123!"

echo "Django URL: $DJANGO_URL"
echo "FastAPI URL: $FASTAPI_URL"
echo "Test Email: $TEST_EMAIL"

# ====================
# STEP 1: CHECK SERVERS ARE RUNNING
# ====================

echo ""
echo "============================================"
echo "STEP 1: CHECKING SERVERS"
echo "============================================"

# Check Django
echo "Checking Django server..."
curl -s -o /dev/null -w "Django Status: %{http_code}\n" "$DJANGO_URL/admin/"

# Check FastAPI
echo "Checking FastAPI server..."
curl -s -o /dev/null -w "FastAPI Status: %{http_code}\n" "$FASTAPI_URL/"

# Check FastAPI health from Django
echo "Checking Django -> FastAPI connection..."
curl -s "$DJANGO_URL/api/ai/health/"
echo ""

# ====================
# STEP 2: AUTHENTICATION TESTS
# ====================

echo ""
echo "============================================"
echo "STEP 2: AUTHENTICATION TESTS"
echo "============================================"

# 2.1 Register new user (skip if user exists)
echo ""
echo "2.1 Registering new user..."
curl -s -X POST "$DJANGO_URL/api/auth/register/" \
  -H "Content-Type: application/json" \
  -d "{
    \"name\": \"Test User\",
    \"email\": \"$TEST_EMAIL\",
    \"password\": \"$TEST_PASSWORD\",
    \"confirm_password\": \"$TEST_PASSWORD\"
  }" | python3 -m json.tool 2>/dev/null || echo "Response received"

# 2.2 Login
echo ""
echo "2.2 Logging in..."
LOGIN_RESPONSE=$(curl -s -X POST "$DJANGO_URL/api/auth/login/" \
  -H "Content-Type: application/json" \
  -d "{
    \"email\": \"$TEST_EMAIL\",
    \"password\": \"$TEST_PASSWORD\"
  }")

echo "$LOGIN_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$LOGIN_RESPONSE"

# Extract token (adjust based on your response structure)
ACCESS_TOKEN=$(echo "$LOGIN_RESPONSE" | grep -o '"access":"[^"]*"' | cut -d'"' -f4)

if [ -z "$ACCESS_TOKEN" ]; then
  # Try alternative extraction
  ACCESS_TOKEN=$(echo "$LOGIN_RESPONSE" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('data',{}).get('tokens',{}).get('access','') or d.get('tokens',{}).get('access','') or d.get('access',''))" 2>/dev/null)
fi

if [ -n "$ACCESS_TOKEN" ]; then
  echo ""
  echo "✅ Access Token obtained: ${ACCESS_TOKEN:0:50}..."
else
  echo ""
  echo "❌ Could not extract token. Check if OTP verification is needed."
  echo "If OTP required, run:"
  echo "curl -X POST \"$DJANGO_URL/api/auth/verify-otp/\" -H \"Content-Type: application/json\" -d '{\"email\": \"$TEST_EMAIL\", \"otp\": \"YOUR_OTP\"}'"
fi

# 2.3 Get Profile
echo ""
echo "2.3 Getting user profile..."
curl -s -X GET "$DJANGO_URL/api/auth/profile/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null || echo "Response received"

# ====================
# STEP 3: PAYMENT TESTS
# ====================

echo ""
echo "============================================"
echo "STEP 3: PAYMENT TESTS"
echo "============================================"

# 3.1 Get subscription plans
echo ""
echo "3.1 Getting subscription plans..."
curl -s -X GET "$DJANGO_URL/api/payments/subscriptions/plans/" | python3 -m json.tool 2>/dev/null || echo "Response received"

# 3.2 Get current subscription
echo ""
echo "3.2 Getting current subscription..."
curl -s -X GET "$DJANGO_URL/api/payments/subscriptions/current/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null || echo "Response received"

# 3.3 Get current usage
echo ""
echo "3.3 Getting current usage..."
curl -s -X GET "$DJANGO_URL/api/payments/usage/current/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null || echo "Response received"

# ====================
# STEP 4: AI SERVICES - USAGE CHECK
# ====================

echo ""
echo "============================================"
echo "STEP 4: AI SERVICES - USAGE CHECK"
echo "============================================"

# 4.1 Get AI usage summary
echo ""
echo "4.1 Getting AI usage summary..."
curl -s -X GET "$DJANGO_URL/api/ai/usage/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null || echo "Response received"

# ====================
# STEP 5: AI SERVICES - ITINERARY TESTS
# ====================

echo ""
echo "============================================"
echo "STEP 5: AI SERVICES - ITINERARY TESTS"
echo "============================================"

# 5.1 Create itinerary
echo ""
echo "5.1 Creating itinerary (this may take 30-60 seconds)..."
ITINERARY_RESPONSE=$(curl -s -X POST "$DJANGO_URL/api/ai/itineraries/create/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "destination": "Paris",
    "budget": 3000,
    "duration": 5,
    "travelers": 2,
    "activity_preference": "moderate",
    "include_flights": true,
    "include_hotels": true,
    "user_location": "New York"
  }')

echo "$ITINERARY_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$ITINERARY_RESPONSE"

# Extract itinerary ID
ITINERARY_ID=$(echo "$ITINERARY_RESPONSE" | grep -o '"itinerary_id":"[^"]*"' | cut -d'"' -f4)

if [ -z "$ITINERARY_ID" ]; then
  ITINERARY_ID=$(echo "$ITINERARY_RESPONSE" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('data',{}).get('itinerary_id',''))" 2>/dev/null)
fi

if [ -n "$ITINERARY_ID" ]; then
  echo ""
  echo "✅ Itinerary ID: $ITINERARY_ID"
else
  echo ""
  echo "⚠️ Could not extract itinerary ID (might be limit reached)"
fi

# 5.2 List itineraries
echo ""
echo "5.2 Listing itineraries..."
curl -s -X GET "$DJANGO_URL/api/ai/itineraries/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null || echo "Response received"

# 5.3 Get itinerary details (if we have an ID)
if [ -n "$ITINERARY_ID" ]; then
  echo ""
  echo "5.3 Getting itinerary details..."
  curl -s -X GET "$DJANGO_URL/api/ai/itineraries/$ITINERARY_ID/" \
    -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null | head -100
fi

# ====================
# STEP 6: AI SERVICES - CHAT TESTS
# ====================

echo ""
echo "============================================"
echo "STEP 6: AI SERVICES - CHAT TESTS"
echo "============================================"

if [ -n "$ITINERARY_ID" ]; then
  # 6.1 Send chat message
  echo ""
  echo "6.1 Sending chat message..."
  curl -s -X POST "$DJANGO_URL/api/ai/chat/" \
    -H "Authorization: Bearer $ACCESS_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
      \"itinerary_id\": \"$ITINERARY_ID\",
      \"message\": \"What activities are planned for day 1?\"
    }" | python3 -m json.tool 2>/dev/null || echo "Response received"

  # 6.2 Get chat history
  echo ""
  echo "6.2 Getting chat history..."
  curl -s -X GET "$DJANGO_URL/api/ai/chat/$ITINERARY_ID/history/" \
    -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null || echo "Response received"
else
  echo "Skipping chat tests (no itinerary ID)"
fi

# ====================
# STEP 7: AI SERVICES - PHOTO TESTS
# ====================

echo ""
echo "============================================"
echo "STEP 7: AI SERVICES - PHOTO TESTS"
echo "============================================"

# Create a test image
echo "Creating test image..."
echo "iVBORw0KGgoAAAANSUhEUgAAAAoAAAAKCAYAAACNMs+9AAAAFUlEQVR42mP8z8BQz0AEYBxVSF+FABJADq0kq/5pAAAAAElFTkSuQmCC" | base64 -d > /tmp/test_photo.png 2>/dev/null

# 7.1 Upload photo
echo ""
echo "7.1 Uploading photo..."
PHOTO_RESPONSE=$(curl -s -X POST "$DJANGO_URL/api/ai/photos/upload/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -F "file=@/tmp/test_photo.png")

echo "$PHOTO_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$PHOTO_RESPONSE"

# Extract photo ID
PHOTO_ID=$(echo "$PHOTO_RESPONSE" | grep -o '"id":"[^"]*"' | cut -d'"' -f4)

if [ -z "$PHOTO_ID" ]; then
  PHOTO_ID=$(echo "$PHOTO_RESPONSE" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('data',{}).get('id',''))" 2>/dev/null)
fi

if [ -n "$PHOTO_ID" ]; then
  echo ""
  echo "✅ Photo ID: $PHOTO_ID"
fi

# 7.2 List photos
echo ""
echo "7.2 Listing photos..."
curl -s -X GET "$DJANGO_URL/api/ai/photos/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null || echo "Response received"

# ====================
# STEP 8: AI SERVICES - VIDEO TESTS
# ====================

echo ""
echo "============================================"
echo "STEP 8: AI SERVICES - VIDEO TESTS"
echo "============================================"

if [ -n "$ITINERARY_ID" ] && [ -n "$PHOTO_ID" ]; then
  # 8.1 Generate video
  echo ""
  echo "8.1 Starting video generation..."
  VIDEO_RESPONSE=$(curl -s -X POST "$DJANGO_URL/api/ai/videos/generate/" \
    -H "Authorization: Bearer $ACCESS_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
      \"itinerary_id\": \"$ITINERARY_ID\",
      \"photo_id\": \"$PHOTO_ID\",
      \"quality\": \"standard\"
    }")

  echo "$VIDEO_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$VIDEO_RESPONSE"

  # Extract video ID
  VIDEO_ID=$(echo "$VIDEO_RESPONSE" | grep -o '"video_id":"[^"]*"' | cut -d'"' -f4)

  if [ -n "$VIDEO_ID" ]; then
    echo ""
    echo "✅ Video ID: $VIDEO_ID"

    # 8.2 Check video status
    echo ""
    echo "8.2 Checking video status..."
    sleep 2
    curl -s -X GET "$DJANGO_URL/api/ai/videos/$VIDEO_ID/status/" \
      -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null || echo "Response received"
  fi
else
  echo "Skipping video tests (missing itinerary_id or photo_id)"
fi

# 8.3 List videos
echo ""
echo "8.3 Listing videos..."
curl -s -X GET "$DJANGO_URL/api/ai/videos/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null || echo "Response received"

# ====================
# STEP 9: ERROR HANDLING TESTS
# ====================

echo ""
echo "============================================"
echo "STEP 9: ERROR HANDLING TESTS"
echo "============================================"

# 9.1 Test without token (should fail)
echo ""
echo "9.1 Testing without token (should fail)..."
curl -s -X GET "$DJANGO_URL/api/ai/itineraries/" | python3 -m json.tool 2>/dev/null || echo "Response received"

# 9.2 Test with invalid token (should fail)
echo ""
echo "9.2 Testing with invalid token (should fail)..."
curl -s -X GET "$DJANGO_URL/api/ai/itineraries/" \
  -H "Authorization: Bearer invalid_token" | python3 -m json.tool 2>/dev/null || echo "Response received"

# 9.3 Test non-existent resource (should return 404)
echo ""
echo "9.3 Testing non-existent itinerary (should return 404)..."
curl -s -X GET "$DJANGO_URL/api/ai/itineraries/00000000-0000-0000-0000-000000000000/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" | python3 -m json.tool 2>/dev/null || echo "Response received"

# ====================
# SUMMARY
# ====================

echo ""
echo "============================================"
echo "TEST SUMMARY"
echo "============================================"
echo ""
echo "Django URL: $DJANGO_URL"
echo "FastAPI URL: $FASTAPI_URL"
echo "Test Email: $TEST_EMAIL"
echo ""
echo "Resources:"
echo "  Access Token: ${ACCESS_TOKEN:0:30}..."
echo "  Itinerary ID: $ITINERARY_ID"
echo "  Photo ID: $PHOTO_ID"
echo "  Video ID: $VIDEO_ID"
echo ""
echo "============================================"
echo "TESTS COMPLETE"
echo "============================================"
