#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
PASS=0; FAIL=0
pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; ((PASS++)); }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; ((FAIL++)); }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo -e "${BLUE}=== Lab 06: for_each ===${NC}"
echo ""

# 1. .terraform directory exists
if [ -d ".terraform" ]; then
  pass ".terraform directory exists (terraform init was run)"
else
  fail ".terraform directory missing — run: terraform init"
fi

# 2. terraform.tfstate exists
if [ -f "terraform.tfstate" ]; then
  pass "terraform.tfstate exists (terraform apply was run)"
else
  fail "terraform.tfstate missing — run: terraform apply"
fi

# 3. output/config-database.txt exists
if [ -f "output/config-database.txt" ]; then
  pass "output/config-database.txt exists"
else
  fail "output/config-database.txt missing"
fi

# 4. output/config-cache.txt exists
if [ -f "output/config-cache.txt" ]; then
  pass "output/config-cache.txt exists"
else
  fail "output/config-cache.txt missing"
fi

# 5. output/config-api.txt exists
if [ -f "output/config-api.txt" ]; then
  pass "output/config-api.txt exists"
else
  fail "output/config-api.txt missing"
fi

# 6. output/config-worker.txt exists
if [ -f "output/config-worker.txt" ]; then
  pass "output/config-worker.txt exists"
else
  fail "output/config-worker.txt missing"
fi

# 7. output/env-dev.txt exists
if [ -f "output/env-dev.txt" ]; then
  pass "output/env-dev.txt exists"
else
  fail "output/env-dev.txt missing"
fi

# 8. output/env-staging.txt exists
if [ -f "output/env-staging.txt" ]; then
  pass "output/env-staging.txt exists"
else
  fail "output/env-staging.txt missing"
fi

# 9. output/env-prod.txt exists
if [ -f "output/env-prod.txt" ]; then
  pass "output/env-prod.txt exists"
else
  fail "output/env-prod.txt missing"
fi

# 10. output/registry.txt exists
if [ -f "output/registry.txt" ]; then
  pass "output/registry.txt exists"
else
  fail "output/registry.txt missing"
fi

# 11. terraform state contains configs["database"]
if command -v terraform &>/dev/null; then
  STATE=$(terraform state list 2>/dev/null)
  if echo "$STATE" | grep -q 'configs\["database"\]'; then
    pass "terraform state contains local_file.configs[\"database\"]"
  else
    fail "terraform state missing local_file.configs[\"database\"] — re-run terraform apply"
  fi
else
  echo -e "${YELLOW}  SKIP${NC}: terraform not in PATH — skipping state check"
fi

# 12. terraform output config_keys returns non-empty
if command -v terraform &>/dev/null; then
  CONFIG_KEYS=$(terraform output -raw config_keys 2>/dev/null || terraform output config_keys 2>/dev/null)
  if [ -n "$CONFIG_KEYS" ]; then
    pass "terraform output config_keys returns non-empty value"
  else
    fail "terraform output config_keys returned empty — check outputs.tf"
  fi
else
  echo -e "${YELLOW}  SKIP${NC}: terraform not in PATH — skipping output check"
fi

echo ""
echo "Results: ${PASS} passed / ${FAIL} failed"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
