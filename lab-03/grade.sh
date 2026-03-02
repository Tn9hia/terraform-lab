#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
PASS=0; FAIL=0
pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; ((PASS++)); }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; ((FAIL++)); }

echo -e "${BLUE}=================================================${NC}"
echo -e "${BLUE}  Lab 03: Locals & Expressions — Grade Check     ${NC}"
echo -e "${BLUE}=================================================${NC}"
echo ""

# Sanity check
if [ ! -f "main.tf" ]; then
  echo -e "${RED}ERROR: main.tf not found in current directory.${NC}"
  echo -e "${YELLOW}Please run this script from the lab-03 directory:${NC}"
  echo "  cd /path/to/lab-03 && bash grade.sh"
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

# Check 3: output/app-config.txt exists
if [ -f "output/app-config.txt" ]; then
  pass "output/app-config.txt exists"
else
  fail "output/app-config.txt not found — run: terraform apply"
fi

# Check 4: output/env-info.txt exists
if [ -f "output/env-info.txt" ]; then
  pass "output/env-info.txt exists"
else
  fail "output/env-info.txt not found — run: terraform apply"
fi

# Check 5: output/locals-demo.txt exists
if [ -f "output/locals-demo.txt" ]; then
  pass "output/locals-demo.txt exists"
else
  fail "output/locals-demo.txt not found — run: terraform apply"
fi

# Check 6: main.tf contains locals block
if grep -q "locals {" main.tf; then
  pass "main.tf contains a locals { block"
else
  fail "main.tf does not contain a locals { block"
fi

# Check 7: main.tf contains conditional expression
if grep -q "? " main.tf && grep -q " : " main.tf; then
  pass "main.tf contains conditional (ternary) expressions"
else
  fail "main.tf does not contain conditional expressions (? and :)"
fi

# Terraform output checks (require default variable values)
if command -v terraform &>/dev/null; then
  APP_ID=$(terraform output -raw app_id 2>/dev/null)
  if echo "$APP_ID" | grep -q "myapp-development"; then
    pass "terraform output app_id contains \"myapp-development\": $APP_ID"
  else
    fail "terraform output app_id does not contain \"myapp-development\" — got: \"$APP_ID\""
  fi

  IS_PROD=$(terraform output -raw is_production 2>/dev/null)
  if [ "$IS_PROD" = "false" ]; then
    pass "terraform output is_production returns \"false\" (default environment)"
  else
    fail "terraform output is_production expected \"false\", got: \"$IS_PROD\""
  fi

  LOG_LEVEL=$(terraform output -raw log_level 2>/dev/null)
  if [ "$LOG_LEVEL" = "INFO" ]; then
    pass "terraform output log_level returns \"INFO\" (enable_debug is false)"
  else
    fail "terraform output log_level expected \"INFO\", got: \"$LOG_LEVEL\""
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform command not available — skipping output checks"
fi

echo ""
echo -e "${BLUE}=================================================${NC}"
echo "Results: ${PASS} passed / ${FAIL} failed"
echo -e "${BLUE}=================================================${NC}"

if [ "$FAIL" -eq 0 ]; then
  echo -e "${GREEN}All checks passed! Lab 03 complete.${NC}"
  exit 0
else
  echo -e "${RED}Some checks failed. Review the output above.${NC}"
  exit 1
fi
