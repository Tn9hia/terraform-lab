#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
PASS=0; FAIL=0
pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; ((PASS++)); }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; ((FAIL++)); }

echo -e "${BLUE}=============================================${NC}"
echo -e "${BLUE}  Lab 04: Random Provider — Grade Check      ${NC}"
echo -e "${BLUE}=============================================${NC}"
echo ""

# Sanity check
if [ ! -f "main.tf" ]; then
  echo -e "${RED}ERROR: main.tf not found in current directory.${NC}"
  echo -e "${YELLOW}Please run this script from the lab-04 directory:${NC}"
  echo "  cd /path/to/lab-04 && bash grade.sh"
  exit 1
fi

# Check 1: .terraform directory exists
if [ -d ".terraform" ]; then
  pass ".terraform directory exists (terraform init was run)"
else
  fail ".terraform directory not found — run: terraform init"
fi

# Check 2: terraform.tfstate exists
if [ -f "terraform.tfstate" ]; then
  pass "terraform.tfstate exists (terraform apply was run)"
else
  fail "terraform.tfstate not found — run: terraform apply"
fi

# Check 3: output/random-values.txt exists
if [ -f "output/random-values.txt" ]; then
  pass "output/random-values.txt exists"
else
  fail "output/random-values.txt not found — run: terraform apply"
fi

# Check 4: output/server-info.txt exists
if [ -f "output/server-info.txt" ]; then
  pass "output/server-info.txt exists"
else
  fail "output/server-info.txt not found — run: terraform apply"
fi

# Terraform state and output checks
if command -v terraform &>/dev/null; then
  STATE_LIST=$(terraform state list 2>/dev/null)

  # Check 5: random_id.server_id in state
  if echo "$STATE_LIST" | grep -q "random_id.server_id"; then
    pass "random_id.server_id found in terraform state"
  else
    fail "random_id.server_id not found in terraform state"
  fi

  # Check 6: random_string.username in state
  if echo "$STATE_LIST" | grep -q "random_string.username"; then
    pass "random_string.username found in terraform state"
  else
    fail "random_string.username not found in terraform state"
  fi

  # Check 7: random_password.db_password in state
  if echo "$STATE_LIST" | grep -q "random_password.db_password"; then
    pass "random_password.db_password found in terraform state"
  else
    fail "random_password.db_password not found in terraform state"
  fi

  # Check 8: random_pet.server_name in state
  if echo "$STATE_LIST" | grep -q "random_pet.server_name"; then
    pass "random_pet.server_name found in terraform state"
  else
    fail "random_pet.server_name not found in terraform state"
  fi

  # Check 9: random_shuffle.zone_selection in state
  if echo "$STATE_LIST" | grep -q "random_shuffle.zone_selection"; then
    pass "random_shuffle.zone_selection found in terraform state"
  else
    fail "random_shuffle.zone_selection not found in terraform state"
  fi

  # Check 10: server_name output is non-empty
  SERVER_NAME=$(terraform output -raw server_name 2>/dev/null)
  if [ -n "$SERVER_NAME" ]; then
    pass "terraform output server_name is non-empty: $SERVER_NAME"
  else
    fail "terraform output server_name returned empty"
  fi

  # Check 11: server_id_hex output is non-empty
  SERVER_ID=$(terraform output -raw server_id_hex 2>/dev/null)
  if [ -n "$SERVER_ID" ]; then
    pass "terraform output server_id_hex is non-empty: $SERVER_ID"
  else
    fail "terraform output server_id_hex returned empty"
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform command not available — skipping state and output checks"
fi

echo ""
echo -e "${BLUE}=============================================${NC}"
echo "Results: ${PASS} passed / ${FAIL} failed"
echo -e "${BLUE}=============================================${NC}"

if [ "$FAIL" -eq 0 ]; then
  echo -e "${GREEN}All checks passed! Lab 04 complete.${NC}"
  exit 0
else
  echo -e "${RED}Some checks failed. Review the output above.${NC}"
  exit 1
fi
