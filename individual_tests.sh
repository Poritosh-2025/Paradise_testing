# ============================================================================
# PARADISE TRAVEL - INDIVIDUAL TEST COMMANDS
# ============================================================================
# Copy and paste these commands ONE BY ONE in your terminal
# ============================================================================

# ====================
# FIRST: SET THESE VARIABLES
# ====================

export DJANGO_URL="http://127.0.0.1:8000"
export FASTAPI_URL="http://127.0.0.1:8001"
export TEST_EMAIL="test@paradise.com"
export TEST_PASSWORD="TestPass123!"

# ====================
# 1. SERVER CHECKS
# ====================

# Check Django is running
curl -I $DJANGO_URL/admin/

# Check FastAPI is running
curl $FASTAPI_URL/

# Check FastAPI health from Django
curl $DJANGO_URL/api/ai/health/

# ====================
# 2. REGISTER USER
# ====================

curl -X POST "$DJANGO_URL/api/auth/register/" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@paradise.com",
    "password": "TestPass123!",
    "confirm_password": "TestPass123!"
  }'

# ====================
# 3. VERIFY OTP (if required)
# ====================

# Replace 123456 with actual OTP from email/console
curl -X POST "$DJANGO_URL/api/auth/verify-otp/" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@paradise.com",
    "otp": "123456"
  }'

# ====================
# 4. LOGIN
# ====================

curl -X POST "$DJANGO_URL/api/auth/login/" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@paradise.com",
    "password": "TestPass123!"
  }'

# IMPORTANT: Copy the access token from response and set it:
export ACCESS_TOKEN="paste_your_token_here"

# ====================
# 5. GET PROFILE
# ====================

curl -X GET "$DJANGO_URL/api/auth/profile/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 6. GET SUBSCRIPTION PLANS
# ====================

curl -X GET "$DJANGO_URL/api/payments/subscriptions/plans/"

# ====================
# 7. GET CURRENT SUBSCRIPTION
# ====================

curl -X GET "$DJANGO_URL/api/payments/subscriptions/current/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 8. GET PAYMENT USAGE
# ====================

curl -X GET "$DJANGO_URL/api/payments/usage/current/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 9. GET AI USAGE
# ====================

curl -X GET "$DJANGO_URL/api/ai/usage/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 10. CREATE ITINERARY
# ====================

curl -X POST "$DJANGO_URL/api/ai/itineraries/create/" \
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
  }'

# IMPORTANT: Copy itinerary_id from response and set it:
export ITINERARY_ID="paste_itinerary_id_here"

# ====================
# 11. LIST ITINERARIES
# ====================

curl -X GET "$DJANGO_URL/api/ai/itineraries/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 12. GET ITINERARY DETAILS
# ====================

curl -X GET "$DJANGO_URL/api/ai/itineraries/$ITINERARY_ID/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 13. SEND CHAT MESSAGE
# ====================

curl -X POST "$DJANGO_URL/api/ai/chat/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"itinerary_id\": \"$ITINERARY_ID\",
    \"message\": \"What activities are planned for day 1?\"
  }"

# ====================
# 14. GET CHAT HISTORY
# ====================

curl -X GET "$DJANGO_URL/api/ai/chat/$ITINERARY_ID/history/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 15. UPLOAD PHOTO
# ====================

# First create a test image (or use your own)
echo "iVBORw0KGgoAAAANSUhEUgAAAAoAAAAKCAYAAACNMs+9AAAAFUlEQVR42mP8z8BQz0AEYBxVSF+FABJADq0kq/5pAAAAAElFTkSuQmCC" | base64 -d > /tmp/test_photo.png

# Upload the photo
curl -X POST "$DJANGO_URL/api/ai/photos/upload/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -F "file=@/tmp/test_photo.png"

# IMPORTANT: Copy photo id from response and set it:
export PHOTO_ID="paste_photo_id_here"

# ====================
# 16. LIST PHOTOS
# ====================

curl -X GET "$DJANGO_URL/api/ai/photos/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 17. GENERATE VIDEO
# ====================

curl -X POST "$DJANGO_URL/api/ai/videos/generate/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"itinerary_id\": \"$ITINERARY_ID\",
    \"photo_id\": \"$PHOTO_ID\",
    \"quality\": \"standard\"
  }"

# IMPORTANT: Copy video_id from response and set it:
export VIDEO_ID="paste_video_id_here"

# ====================
# 18. CHECK VIDEO STATUS
# ====================

curl -X GET "$DJANGO_URL/api/ai/videos/$VIDEO_ID/status/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 19. LIST VIDEOS
# ====================

curl -X GET "$DJANGO_URL/api/ai/videos/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 20. REALLOCATE BUDGET
# ====================

curl -X POST "$DJANGO_URL/api/ai/itineraries/reallocate-budget/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"itinerary_id\": \"$ITINERARY_ID\",
    \"selected_categories\": [\"food\", \"activities\"]
  }"

# ====================
# 21. CREATE SUBSCRIPTION CHECKOUT
# ====================

curl -X POST "$DJANGO_URL/api/payments/checkout/subscription/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "plan_type": "premium",
    "success_url": "http://localhost:5500/pages/payment-success.html",
    "cancel_url": "http://localhost:5500/pages/pricing.html"
  }'

# ====================
# 22. CREATE VIDEO CHECKOUT (for Basic users)
# ====================

curl -X POST "$DJANGO_URL/api/payments/checkout/video/" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "success_url": "http://localhost:5500/pages/payment-success.html",
    "cancel_url": "http://localhost:5500/pages/dashboard.html"
  }'

# ====================
# 23. REFRESH TOKEN
# ====================

# Replace with your refresh token
curl -X POST "$DJANGO_URL/api/auth/token/refresh/" \
  -H "Content-Type: application/json" \
  -d '{
    "refresh": "paste_refresh_token_here"
  }'

# ====================
# 24. ERROR TESTS
# ====================

# Test without token (should fail with 401)
curl -X GET "$DJANGO_URL/api/ai/itineraries/"

# Test invalid token (should fail with 401)
curl -X GET "$DJANGO_URL/api/ai/itineraries/" \
  -H "Authorization: Bearer invalid_token"

# Test non-existent resource (should fail with 404)
curl -X GET "$DJANGO_URL/api/ai/itineraries/00000000-0000-0000-0000-000000000000/" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

# ====================
# 25. QUICK FULL TEST (Run after login)
# ====================

echo "=== Profile ===" && curl -s "$DJANGO_URL/api/auth/profile/" -H "Authorization: Bearer $ACCESS_TOKEN" && echo "" && \
echo "=== Plans ===" && curl -s "$DJANGO_URL/api/payments/subscriptions/plans/" && echo "" && \
echo "=== AI Usage ===" && curl -s "$DJANGO_URL/api/ai/usage/" -H "Authorization: Bearer $ACCESS_TOKEN" && echo "" && \
echo "=== Itineraries ===" && curl -s "$DJANGO_URL/api/ai/itineraries/" -H "Authorization: Bearer $ACCESS_TOKEN" && echo ""
