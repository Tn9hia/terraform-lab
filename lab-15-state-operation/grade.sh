#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
PASS=0; FAIL=0
pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; ((PASS++)); }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; ((FAIL++)); }

echo -e "${BLUE}=== Lab 15: State Operations ===${NC}"
echo ""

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

# Check 3: output/app-config.txt exists
if [ -f "output/app-config.txt" ]; then
  pass "output/app-config.txt exists"
else
  fail "output/app-config.txt not found"
fi

# Check 4: output/worker-0.txt exists
if [ -f "output/worker-0.txt" ]; then
  pass "output/worker-0.txt exists"
else
  fail "output/worker-0.txt not found"
fi

# Check 5: output/state-info.txt exists
if [ -f "output/state-info.txt" ]; then
  pass "output/state-info.txt exists"
else
  fail "output/state-info.txt not found"
fi

# Check 6: quiz.txt exists
if [ -f "quiz.txt" ]; then
  pass "quiz.txt exists"
else
  fail "quiz.txt not found"
fi

# Helper function to extract quiz answer
get_answer() {
  local key="$1"
  local value
  value=$(grep "^${key}=" quiz.txt 2>/dev/null | sed "s/^${key}=//" | tr -d '[:space:]' | tr '[:upper:]' '[:lower:]')
  echo "$value"
}

# Check 7: ANSWER_Q1 = "terraform state list"
if [ -f "quiz.txt" ]; then
  Q1=$(get_answer "ANSWER_Q1")
  EXPECTED_Q1="terraformstatelist"
  if [ "$Q1" = "$EXPECTED_Q1" ]; then
    pass "Q1: Correct! 'terraform state list' lists all resources in state"
  else
    fail "Q1: Expected 'terraform state list', got '$(grep "^ANSWER_Q1=" quiz.txt | sed "s/^ANSWER_Q1=//" | tr -d '\r')'"
  fi
else
  fail "quiz.txt missing — cannot check Q1"
fi

# Check 8: ANSWER_Q2 = "terraform state show"
if [ -f "quiz.txt" ]; then
  Q2=$(get_answer "ANSWER_Q2")
  EXPECTED_Q2="terraformstateshow"
  if [ "$Q2" = "$EXPECTED_Q2" ]; then
    pass "Q2: Correct! 'terraform state show' displays resource details"
  else
    fail "Q2: Expected 'terraform state show', got '$(grep "^ANSWER_Q2=" quiz.txt | sed "s/^ANSWER_Q2=//" | tr -d '\r')'"
  fi
else
  fail "quiz.txt missing — cannot check Q2"
fi

# Check 9: ANSWER_Q3 = "terraform state mv"
if [ -f "quiz.txt" ]; then
  Q3=$(get_answer "ANSWER_Q3")
  EXPECTED_Q3="terraformstatemv"
  if [ "$Q3" = "$EXPECTED_Q3" ]; then
    pass "Q3: Correct! 'terraform state mv' renames a resource in state"
  else
    fail "Q3: Expected 'terraform state mv', got '$(grep "^ANSWER_Q3=" quiz.txt | sed "s/^ANSWER_Q3=//" | tr -d '\r')'"
  fi
else
  fail "quiz.txt missing — cannot check Q3"
fi

# Check 10: ANSWER_Q4 = "terraform state rm"
if [ -f "quiz.txt" ]; then
  Q4=$(get_answer "ANSWER_Q4")
  EXPECTED_Q4="terraformstaterm"
  if [ "$Q4" = "$EXPECTED_Q4" ]; then
    pass "Q4: Correct! 'terraform state rm' removes a resource from state without destroying it"
  else
    fail "Q4: Expected 'terraform state rm', got '$(grep "^ANSWER_Q4=" quiz.txt | sed "s/^ANSWER_Q4=//" | tr -d '\r')'"
  fi
else
  fail "quiz.txt missing — cannot check Q4"
fi

# Check 11: ANSWER_Q5 = "terraform.tfstate"
if [ -f "quiz.txt" ]; then
  Q5=$(get_answer "ANSWER_Q5")
  EXPECTED_Q5="terraform.tfstate"
  if [ "$Q5" = "$EXPECTED_Q5" ]; then
    pass "Q5: Correct! 'terraform.tfstate' is the default local state filename"
  else
    fail "Q5: Expected 'terraform.tfstate', got '$(grep "^ANSWER_Q5=" quiz.txt | sed "s/^ANSWER_Q5=//" | tr -d '\r')'"
  fi
else
  fail "quiz.txt missing — cannot check Q5"
fi

# Check 12: terraform state list contains random_id.app_id (if terraform available)
if command -v terraform &>/dev/null; then
  STATE_LIST=$(terraform state list 2>/dev/null)
  if echo "$STATE_LIST" | grep -q "random_id.app_id"; then
    pass "terraform state list contains 'random_id.app_id'"
  else
    fail "'random_id.app_id' not found in terraform state list"
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform not found — skipping state list check"
fi

echo ""
echo "Results: ${PASS} passed / ${FAIL} failed"

if [ "$FAIL" -eq 0 ]; then
  exit 0
else
  exit 1
fi
