#!/bin/bash

# Gym Trainer App - CRUD Operations Test Script
# Tests all backend endpoints
# Usage: bash test-all-endpoints.sh

BASE_URL="http://localhost:3000/api/v1"
RESULTS_FILE="test-results.log"

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Counters
PASSED=0
FAILED=0

# Log function
log_test() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> $RESULTS_FILE
}

# Test function
test_endpoint() {
    local method=$1
    local endpoint=$2
    local data=$3
    local expected_code=$4
    local description=$5

    echo -e "${YELLOW}Testing: $description${NC}"
    
    if [ -z "$data" ]; then
        response=$(curl -s -w "\n%{http_code}" -X $method "$BASE_URL$endpoint")
    else
        response=$(curl -s -w "\n%{http_code}" -X $method "$BASE_URL$endpoint" \
            -H "Content-Type: application/json" \
            -d "$data")
    fi

    http_code=$(echo "$response" | tail -n 1)
    body=$(echo "$response" | head -n -1)

    if [ "$http_code" == "$expected_code" ]; then
        echo -e "${GREEN}✅ PASSED${NC} - Status: $http_code"
        PASSED=$((PASSED + 1))
        log_test "PASSED: $description (Status: $http_code)"
    else
        echo -e "${RED}❌ FAILED${NC} - Expected: $expected_code, Got: $http_code"
        FAILED=$((FAILED + 1))
        log_test "FAILED: $description (Expected: $expected_code, Got: $http_code)"
    fi
    echo ""
}

# Clear previous results
> $RESULTS_FILE

echo -e "${YELLOW}========================================${NC}"
echo -e "${YELLOW}Gym Trainer App - API Test Suite${NC}"
echo -e "${YELLOW}========================================${NC}\n"

# ============================================
# AUTH ENDPOINTS
# ============================================
echo -e "\n${YELLOW}--- AUTH ENDPOINTS ---${NC}\n"

test_endpoint "POST" "/auth/register" \
    '{"email":"test@example.com","password":"password123","fullName":"Test User","userType":"user"}' \
    "201" \
    "Register New User"

test_endpoint "POST" "/auth/register" \
    '{"email":"trainer@example.com","password":"password123","fullName":"Test Trainer","userType":"trainer"}' \
    "201" \
    "Register Trainer"

test_endpoint "POST" "/auth/register" \
    '{"email":"test@example.com","password":"password123","fullName":"Duplicate"}' \
    "400" \
    "Register Duplicate Email (Should Fail)"

# ============================================
# USERS ENDPOINTS
# ============================================
echo -e "\n${YELLOW}--- USERS ENDPOINTS ---${NC}\n"

test_endpoint "GET" "/users" "" "200" "Search Users (No Query)"

test_endpoint "GET" "/users?query=test&limit=10&offset=0" "" "200" "Search Users (With Query)"

test_endpoint "GET" "/users/test-user-id" "" "200" "Get User Profile"

test_endpoint "PUT" "/users/test-user-id" \
    '{"fullName":"Updated Name","phone":"1234567890"}' \
    "200" \
    "Update User Profile"

test_endpoint "GET" "/users/test-user-id/bookings" "" "200" "Get User Bookings"

# ============================================
# TRAINERS ENDPOINTS
# ============================================
echo -e "\n${YELLOW}--- TRAINERS ENDPOINTS ---${NC}\n"

test_endpoint "GET" "/trainers" "" "200" "Get All Trainers"

test_endpoint "GET" "/trainers?speciality=Bodybuilding&minRating=4.0" "" "200" \
    "Get Trainers with Filters"

test_endpoint "GET" "/trainers/trainer-id-123" "" "200" "Get Trainer Details"

test_endpoint "GET" "/trainers/trainer-id-123/availability" "" "200" \
    "Get Trainer Availability"

test_endpoint "POST" "/trainers/trainer-id-123/availability" \
    '{"date":"2026-05-15","startTime":"09:00","endTime":"10:00","price":50}' \
    "201" \
    "Add Trainer Availability"

# ============================================
# BOOKINGS ENDPOINTS
# ============================================
echo -e "\n${YELLOW}--- BOOKINGS ENDPOINTS ---${NC}\n"

test_endpoint "POST" "/bookings" \
    '{"trainerId":"trainer-123","availabilityId":"avail-456","date":"2026-05-15","startTime":"09:00","endTime":"10:00","price":50}' \
    "201" \
    "Create Booking"

test_endpoint "GET" "/bookings" "" "200" "Get User Bookings"

test_endpoint "GET" "/bookings?status=confirmed&limit=10" "" "200" \
    "Get Bookings with Status Filter"

test_endpoint "GET" "/bookings/booking-id-123" "" "200" "Get Booking Details"

test_endpoint "PUT" "/bookings/booking-id-123" \
    '{"notes":"Updated notes","startTime":"10:00","endTime":"11:00"}' \
    "200" \
    "Update Booking"

test_endpoint "DELETE" "/bookings/booking-id-123" "" "200" "Cancel Booking"

# ============================================
# ADMIN ENDPOINTS
# ============================================
echo -e "\n${YELLOW}--- ADMIN ENDPOINTS ---${NC}\n"

test_endpoint "GET" "/admin/dashboard" "" "200" "Get Admin Dashboard"

test_endpoint "GET" "/admin/users" "" "200" "Get All Users (Admin)"

test_endpoint "GET" "/admin/users?userType=trainer&limit=20" "" "200" \
    "Get Trainers Only (Admin)"

test_endpoint "GET" "/admin/trainers/applications" "" "200" \
    "Get Trainer Applications"

test_endpoint "GET" "/admin/trainers/applications?status=pending" "" "200" \
    "Get Pending Applications"

test_endpoint "POST" "/admin/trainers/applications/app-id-123/approve" \
    '{}' \
    "200" \
    "Approve Trainer Application"

test_endpoint "POST" "/admin/trainers/applications/app-id-456/reject" \
    '{"reason":"Insufficient experience"}' \
    "200" \
    "Reject Trainer Application"

# ============================================
# ERROR HANDLING TESTS
# ============================================
echo -e "\n${YELLOW}--- ERROR HANDLING TESTS ---${NC}\n"

test_endpoint "GET" "/users/non-existent-id" "" "404" "Get Non-existent User"

test_endpoint "POST" "/bookings" \
    '{"trainerId":"trainer-123"}' \
    "400" \
    "Create Booking with Missing Fields"

test_endpoint "PUT" "/users/other-user-id" \
    '{"fullName":"Hack Attempt"}' \
    "403" \
    "Update Other User Profile (Authorization)"

test_endpoint "POST" "/auth/register" \
    '{"email":"invalid-email","password":"123"}' \
    "400" \
    "Register with Invalid Email"

# ============================================
# RESULTS
# ============================================
echo -e "\n${YELLOW}========================================${NC}"
echo -e "${YELLOW}TEST RESULTS${NC}"
echo -e "${YELLOW}========================================${NC}\n"

TOTAL=$((PASSED + FAILED))
PERCENTAGE=$((PASSED * 100 / TOTAL))

echo -e "Total Tests:   $TOTAL"
echo -e "${GREEN}Passed:        $PASSED${NC}"
echo -e "${RED}Failed:        $FAILED${NC}"
echo -e "Success Rate:  ${PERCENTAGE}%\n"

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ ALL TESTS PASSED!${NC}\n"
else
    echo -e "${RED}❌ SOME TESTS FAILED${NC}\n"
    echo "See detailed results in: $RESULTS_FILE"
fi

# Save summary
echo "" >> $RESULTS_FILE
echo "=== SUMMARY ===" >> $RESULTS_FILE
echo "Total Tests: $TOTAL" >> $RESULTS_FILE
echo "Passed: $PASSED" >> $RESULTS_FILE
echo "Failed: $FAILED" >> $RESULTS_FILE
echo "Success Rate: ${PERCENTAGE}%" >> $RESULTS_FILE
