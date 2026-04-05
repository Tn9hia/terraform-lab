#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
PASS=0; FAIL=0
pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; ((PASS++)); }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; ((FAIL++)); }

echo -e "${BLUE}=== Lab 12: Workspaces ===${NC}"
echo ""

# Check 1: .terraform directory exists
if [ -d ".terraform" ]; then
  pass ".terraform directory exists (terraform init was run)"
else
  fail ".terraform directory not found — run: terraform init"
fi

# Check 2: terraform.tfstate OR terraform.tfstate.d exists
if [ -f "terraform.tfstate" ] || [ -d "terraform.tfstate.d" ]; then
  pass "State file or state directory exists (terraform apply was run)"
else
  fail "No terraform.tfstate or terraform.tfstate.d found — run: terraform apply"
fi

# Check 3: terraform workspace show works
if command -v terraform &>/dev/null; then
  WS=$(terraform workspace show 2>/dev/null)
  if [ -n "$WS" ]; then
    pass "terraform workspace show returns: '${WS}'"
  else
    fail "terraform workspace show returned empty output"
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform not found — skipping workspace show check"
fi

# Check 4: output/workspace-info.txt exists
if [ -f "output/workspace-info.txt" ]; then
  pass "output/workspace-info.txt exists"
else
  fail "output/workspace-info.txt not found — run: terraform apply"
fi

# Check 5: At least one workspace config file exists
CONFIG_FOUND=0
for ws in default dev staging prod; do
  if [ -f "output/${ws}-config.txt" ]; then
    CONFIG_FOUND=1
    break
  fi
done

if [ "$CONFIG_FOUND" -eq 1 ]; then
  pass "At least one workspace config file exists in output/"
else
  fail "No workspace config files found in output/ — run: terraform apply"
fi

# Check 6: terraform workspace list shows default
if command -v terraform &>/dev/null; then
  WS_LIST=$(terraform workspace list 2>/dev/null)
  if echo "$WS_LIST" | grep -q "default"; then
    pass "terraform workspace list includes 'default' workspace"
  else
    fail "'default' workspace not found in workspace list"
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform not found — skipping workspace list check"
fi

# Check 7: BONUS — staging workspace config exists
echo ""
echo -e "${BLUE}--- Bonus Checks ---${NC}"
if [ -f "output/staging-config.txt" ]; then
  pass "BONUS: output/staging-config.txt exists (staging workspace was applied)"
else
  echo -e "${YELLOW}⚠ BONUS${NC}: output/staging-config.txt not found"
  echo "        To create it: terraform workspace new staging && terraform apply"
fi

# Check 8: BONUS — prod workspace config exists
if [ -f "output/prod-config.txt" ]; then
  pass "BONUS: output/prod-config.txt exists (prod workspace was applied)"
else
  echo -e "${YELLOW}⚠ BONUS${NC}: output/prod-config.txt not found"
  echo "        To create it: terraform workspace new prod && terraform apply"
fi

echo ""
echo "Results: ${PASS} passed / ${FAIL} failed"

if [ "$FAIL" -eq 0 ]; then
  exit 0
else
  exit 1
fi
