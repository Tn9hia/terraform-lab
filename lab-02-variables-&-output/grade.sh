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
echo -e "${BLUE}  Lab 02: Variables & Outputs — Grade Check  ${NC}"
echo -e "${BLUE}=============================================${NC}"
echo ""

# Sanity check
if [ ! -f "main.tf" ]; then
  echo -e "${RED}ERROR: main.tf not found in current directory.${NC}"
  echo -e "${YELLOW}Please run this script from the lab-02 directory:${NC}"
  echo "  cd /path/to/lab-02 && bash grade.sh"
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

# Check 3: output/project-config.txt exists
if [ -f "output/project-config.txt" ]; then
  pass "output/project-config.txt exists"
else
  fail "output/project-config.txt not found — run: terraform apply"
fi

# Check 4: output/ports-config.txt exists
if [ -f "output/ports-config.txt" ]; then
  pass "output/ports-config.txt exists"
else
  fail "output/ports-config.txt not found — run: terraform apply"
fi

# Check 5: output/tags-config.txt exists
if [ -f "output/tags-config.txt" ]; then
  pass "output/tags-config.txt exists"
else
  fail "output/tags-config.txt not found — run: terraform apply"
fi

# Check 6: output/summary.txt exists
if [ -f "output/summary.txt" ]; then
  pass "output/summary.txt exists"
else
  fail "output/summary.txt not found — run: terraform apply"
fi

# Check 7 & 8: Terraform output checks
if command -v terraform &>/dev/null; then
  PROJECT_NAME=$(terraform output -raw project_name 2>/dev/null)
  if [ -n "$PROJECT_NAME" ]; then
    pass "terraform output project_name returns: $PROJECT_NAME"
  else
    fail "terraform output project_name returned empty"
  fi

  INSTANCE_COUNT=$(terraform output -raw instance_count 2>/dev/null)
  if echo "$INSTANCE_COUNT" | grep -q "3"; then
    pass "terraform output instance_count contains \"3\" (default value)"
  else
    fail "terraform output instance_count did not contain \"3\" — got: \"$INSTANCE_COUNT\""
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform command not available — skipping output checks"
fi

echo ""
echo -e "${BLUE}=============================================${NC}"
echo "Results: ${PASS} passed / ${FAIL} failed"
echo -e "${BLUE}=============================================${NC}"

if [ "$FAIL" -eq 0 ]; then
  echo -e "${GREEN}All checks passed! Lab 02 complete.${NC}"
  exit 0
else
  echo -e "${RED}Some checks failed. Review the output above.${NC}"
  exit 1
fi
