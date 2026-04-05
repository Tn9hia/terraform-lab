#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
PASS=0; FAIL=0
pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; ((PASS++)); }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; ((FAIL++)); }

echo -e "${BLUE}=== Lab 13: Built-in Functions ===${NC}"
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

# Check 3: templates/server.tpl exists
if [ -f "templates/server.tpl" ]; then
  pass "templates/server.tpl exists"
else
  fail "templates/server.tpl not found"
fi

# Check 4: output/01-string-functions.txt exists
if [ -f "output/01-string-functions.txt" ]; then
  pass "output/01-string-functions.txt exists"
else
  fail "output/01-string-functions.txt not found"
fi

# Check 5: output/02-collection-functions.txt exists
if [ -f "output/02-collection-functions.txt" ]; then
  pass "output/02-collection-functions.txt exists"
else
  fail "output/02-collection-functions.txt not found"
fi

# Check 6: output/03-encoding-functions.txt exists
if [ -f "output/03-encoding-functions.txt" ]; then
  pass "output/03-encoding-functions.txt exists"
else
  fail "output/03-encoding-functions.txt not found"
fi

# Check 7: output/04-template-output.txt exists
if [ -f "output/04-template-output.txt" ]; then
  pass "output/04-template-output.txt exists"
else
  fail "output/04-template-output.txt not found"
fi

# Check 8: output/05-all-results.txt exists
if [ -f "output/05-all-results.txt" ]; then
  pass "output/05-all-results.txt exists"
else
  fail "output/05-all-results.txt not found"
fi

# Check 9: output/01-string-functions.txt contains "WEB-SERVER-01"
if [ -f "output/01-string-functions.txt" ]; then
  if grep -q "WEB-SERVER-01" output/01-string-functions.txt; then
    pass "output/01-string-functions.txt contains 'WEB-SERVER-01' (upper() result)"
  else
    fail "output/01-string-functions.txt does not contain 'WEB-SERVER-01' — upper() may not have worked"
  fi
else
  fail "output/01-string-functions.txt missing — cannot check upper() result"
fi

# Check 10: output/04-template-output.txt contains "[server]"
if [ -f "output/04-template-output.txt" ]; then
  if grep -q "\[server\]" output/04-template-output.txt; then
    pass "output/04-template-output.txt contains '[server]' section"
  else
    fail "output/04-template-output.txt does not contain '[server]' — templatefile() may not have worked"
  fi
else
  fail "output/04-template-output.txt missing — cannot check template output"
fi

# Check 11: output/04-template-output.txt contains "ssl = enabled"
if [ -f "output/04-template-output.txt" ]; then
  if grep -q "ssl = enabled" output/04-template-output.txt; then
    pass "output/04-template-output.txt contains 'ssl = enabled' (for loop in template worked)"
  else
    fail "output/04-template-output.txt does not contain 'ssl = enabled' — template for loop may not have worked"
  fi
else
  fail "output/04-template-output.txt missing — cannot check for loop result"
fi

# Check 12: output/03-encoding-functions.txt contains "base64encode"
if [ -f "output/03-encoding-functions.txt" ]; then
  if grep -q "base64encode" output/03-encoding-functions.txt; then
    pass "output/03-encoding-functions.txt contains 'base64encode' label"
  else
    fail "output/03-encoding-functions.txt does not contain 'base64encode'"
  fi
else
  fail "output/03-encoding-functions.txt missing — cannot check encoding output"
fi

# Check 13: terraform output upper_name returns "WEB-SERVER-01" (if terraform available)
if command -v terraform &>/dev/null; then
  UPPER_NAME=$(terraform output -raw upper_name 2>/dev/null)
  if [ "$UPPER_NAME" = "WEB-SERVER-01" ]; then
    pass "terraform output upper_name = 'WEB-SERVER-01'"
  else
    fail "terraform output upper_name returned '${UPPER_NAME}' (expected 'WEB-SERVER-01')"
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform not found — skipping output check"
fi

echo ""
echo "Results: ${PASS} passed / ${FAIL} failed"

if [ "$FAIL" -eq 0 ]; then
  exit 0
else
  exit 1
fi
