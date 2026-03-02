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

echo -e "${BLUE}=== Lab 09: Lifecycle & depends_on ===${NC}"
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

# 3. output/base-config.txt exists
if [ -f "output/base-config.txt" ]; then
  pass "output/base-config.txt exists"
else
  fail "output/base-config.txt missing — run: terraform apply"
fi

# 4. output/app-config.txt exists
if [ -f "output/app-config.txt" ]; then
  pass "output/app-config.txt exists"
else
  fail "output/app-config.txt missing — run: terraform apply"
fi

# 5. output/stable-config.txt exists
if [ -f "output/stable-config.txt" ]; then
  pass "output/stable-config.txt exists"
else
  fail "output/stable-config.txt missing — run: terraform apply"
fi

# 6. output/setup-log.txt exists
if [ -f "output/setup-log.txt" ]; then
  pass "output/setup-log.txt exists (provisioner ran)"
else
  fail "output/setup-log.txt missing — provisioner may not have run"
fi

# 7. setup-log.txt contains "Setup complete"
if [ -f "output/setup-log.txt" ]; then
  if grep -q "Setup complete" "output/setup-log.txt"; then
    pass "output/setup-log.txt contains 'Setup complete'"
  else
    fail "output/setup-log.txt does not contain 'Setup complete'"
  fi
else
  fail "output/setup-log.txt missing — cannot check content"
fi

# 8. terraform state contains null_resource.setup_task
if command -v terraform &>/dev/null; then
  STATE=$(terraform state list 2>/dev/null)
  if echo "$STATE" | grep -q "null_resource.setup_task"; then
    pass "terraform state contains null_resource.setup_task"
  else
    fail "terraform state missing null_resource.setup_task — re-run terraform apply"
  fi
else
  echo -e "${YELLOW}  SKIP${NC}: terraform not in PATH — skipping state check"
fi

# 9. main.tf contains create_before_destroy
if grep -q "create_before_destroy" main.tf 2>/dev/null; then
  pass "main.tf contains 'create_before_destroy' lifecycle argument"
else
  fail "main.tf does not contain 'create_before_destroy'"
fi

# 10. main.tf contains ignore_changes
if grep -q "ignore_changes" main.tf 2>/dev/null; then
  pass "main.tf contains 'ignore_changes' lifecycle argument"
else
  fail "main.tf does not contain 'ignore_changes'"
fi

# 11. main.tf contains depends_on
if grep -q "depends_on" main.tf 2>/dev/null; then
  pass "main.tf contains 'depends_on'"
else
  fail "main.tf does not contain 'depends_on'"
fi

echo ""
echo "Results: ${PASS} passed / ${FAIL} failed"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
