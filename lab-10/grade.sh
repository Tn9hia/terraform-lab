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

echo -e "${BLUE}=== Lab 10: Provisioners ===${NC}"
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

# 3. output/task-config.txt exists
if [ -f "output/task-config.txt" ]; then
  pass "output/task-config.txt exists"
else
  fail "output/task-config.txt missing — run: terraform apply"
fi

# 4. output/timestamp.txt exists
if [ -f "output/timestamp.txt" ]; then
  pass "output/timestamp.txt exists (local-exec provisioner ran)"
else
  fail "output/timestamp.txt missing — provisioner may not have run"
fi

# 5. output/static-task.txt exists
if [ -f "output/static-task.txt" ]; then
  pass "output/static-task.txt exists"
else
  fail "output/static-task.txt missing — static_task provisioner may not have run"
fi

# 6. timestamp.txt contains "Task:"
if [ -f "output/timestamp.txt" ]; then
  if grep -q "Task:" "output/timestamp.txt"; then
    pass "output/timestamp.txt contains 'Task:'"
  else
    fail "output/timestamp.txt does not contain 'Task:'"
  fi
else
  fail "output/timestamp.txt missing — cannot check content"
fi

# 7. timestamp.txt contains "Timestamp:"
if [ -f "output/timestamp.txt" ]; then
  if grep -q "Timestamp:" "output/timestamp.txt"; then
    pass "output/timestamp.txt contains 'Timestamp:'"
  else
    fail "output/timestamp.txt does not contain 'Timestamp:'"
  fi
else
  fail "output/timestamp.txt missing — cannot check content"
fi

# 8. timestamp.txt contains "Provisioner completed successfully"
if [ -f "output/timestamp.txt" ]; then
  if grep -q "Provisioner completed successfully" "output/timestamp.txt"; then
    pass "output/timestamp.txt contains 'Provisioner completed successfully'"
  else
    fail "output/timestamp.txt does not contain 'Provisioner completed successfully'"
  fi
else
  fail "output/timestamp.txt missing — cannot check content"
fi

# 9. terraform state contains null_resource.timestamp_writer
if command -v terraform &>/dev/null; then
  STATE=$(terraform state list 2>/dev/null)
  if echo "$STATE" | grep -q "null_resource.timestamp_writer"; then
    pass "terraform state contains null_resource.timestamp_writer"
  else
    fail "terraform state missing null_resource.timestamp_writer — re-run terraform apply"
  fi
else
  echo -e "${YELLOW}  SKIP${NC}: terraform not in PATH — skipping state check"
fi

# 10. terraform state contains null_resource.static_task
if command -v terraform &>/dev/null; then
  STATE=$(terraform state list 2>/dev/null)
  if echo "$STATE" | grep -q "null_resource.static_task"; then
    pass "terraform state contains null_resource.static_task"
  else
    fail "terraform state missing null_resource.static_task — re-run terraform apply"
  fi
else
  echo -e "${YELLOW}  SKIP${NC}: terraform not in PATH — skipping state check"
fi

echo ""
echo "Results: ${PASS} passed / ${FAIL} failed"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
