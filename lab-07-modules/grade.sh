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

echo -e "${BLUE}=== Lab 07: Modules ===${NC}"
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

# 3. modules/file-bundle/main.tf exists
if [ -f "modules/file-bundle/main.tf" ]; then
  pass "modules/file-bundle/main.tf exists"
else
  fail "modules/file-bundle/main.tf missing"
fi

# 4. modules/file-bundle/variables.tf exists
if [ -f "modules/file-bundle/variables.tf" ]; then
  pass "modules/file-bundle/variables.tf exists"
else
  fail "modules/file-bundle/variables.tf missing"
fi

# 5. modules/file-bundle/outputs.tf exists
if [ -f "modules/file-bundle/outputs.tf" ]; then
  pass "modules/file-bundle/outputs.tf exists"
else
  fail "modules/file-bundle/outputs.tf missing"
fi

# 6. output/app-config.txt exists
if [ -f "output/app-config.txt" ]; then
  pass "output/app-config.txt exists"
else
  fail "output/app-config.txt missing"
fi

# 7. output/app-secrets.txt exists
if [ -f "output/app-secrets.txt" ]; then
  pass "output/app-secrets.txt exists"
else
  fail "output/app-secrets.txt missing"
fi

# 8. output/app-readme.txt exists
if [ -f "output/app-readme.txt" ]; then
  pass "output/app-readme.txt exists"
else
  fail "output/app-readme.txt missing"
fi

# 9. output/infra-network.txt exists
if [ -f "output/infra-network.txt" ]; then
  pass "output/infra-network.txt exists"
else
  fail "output/infra-network.txt missing"
fi

# 10. output/infra-compute.txt exists
if [ -f "output/infra-compute.txt" ]; then
  pass "output/infra-compute.txt exists"
else
  fail "output/infra-compute.txt missing"
fi

# 11. output/infra-storage.txt exists
if [ -f "output/infra-storage.txt" ]; then
  pass "output/infra-storage.txt exists"
else
  fail "output/infra-storage.txt missing"
fi

# 12. terraform output app_file_count returns "3"
if command -v terraform &>/dev/null; then
  APP_COUNT=$(terraform output -raw app_file_count 2>/dev/null)
  if [ "$APP_COUNT" = "3" ]; then
    pass "terraform output app_file_count returns 3"
  else
    fail "terraform output app_file_count expected 3, got: '${APP_COUNT}'"
  fi
else
  echo -e "${YELLOW}  SKIP${NC}: terraform not in PATH — skipping output check"
fi

# 13. terraform output infra_file_count returns "3"
if command -v terraform &>/dev/null; then
  INFRA_COUNT=$(terraform output -raw infra_file_count 2>/dev/null)
  if [ "$INFRA_COUNT" = "3" ]; then
    pass "terraform output infra_file_count returns 3"
  else
    fail "terraform output infra_file_count expected 3, got: '${INFRA_COUNT}'"
  fi
else
  echo -e "${YELLOW}  SKIP${NC}: terraform not in PATH — skipping output check"
fi

echo ""
echo "Results: ${PASS} passed / ${FAIL} failed"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
