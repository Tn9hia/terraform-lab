#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
PASS=0; FAIL=0
pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; ((PASS++)); }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; ((FAIL++)); }

echo -e "${BLUE}=== Lab 14: Module Composition ===${NC}"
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

# Check 3: modules/network-sim/main.tf exists
if [ -f "modules/network-sim/main.tf" ]; then
  pass "modules/network-sim/main.tf exists"
else
  fail "modules/network-sim/main.tf not found"
fi

# Check 4: modules/app-sim/main.tf exists
if [ -f "modules/app-sim/main.tf" ]; then
  pass "modules/app-sim/main.tf exists"
else
  fail "modules/app-sim/main.tf not found"
fi

# Check 5: modules/db-sim/main.tf exists
if [ -f "modules/db-sim/main.tf" ]; then
  pass "modules/db-sim/main.tf exists"
else
  fail "modules/db-sim/main.tf not found"
fi

# Check 6: output/dev-network.cfg exists
if [ -f "output/dev-network.cfg" ]; then
  pass "output/dev-network.cfg exists"
else
  fail "output/dev-network.cfg not found"
fi

# Check 7: output/dev-vpc.cfg exists
if [ -f "output/dev-vpc.cfg" ]; then
  pass "output/dev-vpc.cfg exists"
else
  fail "output/dev-vpc.cfg not found"
fi

# Check 8: output/dev-app.cfg exists
if [ -f "output/dev-app.cfg" ]; then
  pass "output/dev-app.cfg exists"
else
  fail "output/dev-app.cfg not found"
fi

# Check 9: output/dev-app-env.cfg exists
if [ -f "output/dev-app-env.cfg" ]; then
  pass "output/dev-app-env.cfg exists"
else
  fail "output/dev-app-env.cfg not found"
fi

# Check 10: output/dev-db.cfg exists
if [ -f "output/dev-db.cfg" ]; then
  pass "output/dev-db.cfg exists"
else
  fail "output/dev-db.cfg not found"
fi

# Check 11: output/architecture.txt exists
if [ -f "output/architecture.txt" ]; then
  pass "output/architecture.txt exists"
else
  fail "output/architecture.txt not found"
fi

# Check 12: output/architecture.txt contains "network_id"
if [ -f "output/architecture.txt" ]; then
  if grep -q "network_id" output/architecture.txt; then
    pass "output/architecture.txt contains 'network_id' (output chaining worked)"
  else
    fail "output/architecture.txt does not contain 'network_id'"
  fi
else
  fail "output/architecture.txt missing — cannot check content"
fi

# Check 13: output/architecture.txt contains "app_id"
if [ -f "output/architecture.txt" ]; then
  if grep -q "app_id" output/architecture.txt; then
    pass "output/architecture.txt contains 'app_id' (output chaining worked)"
  else
    fail "output/architecture.txt does not contain 'app_id'"
  fi
else
  fail "output/architecture.txt missing — cannot check content"
fi

# Checks 14-16: terraform output checks (if terraform available)
if command -v terraform &>/dev/null; then
  NETWORK_ID=$(terraform output -raw network_id 2>/dev/null)
  if [ -n "$NETWORK_ID" ]; then
    pass "terraform output network_id is non-empty: '${NETWORK_ID}'"
  else
    fail "terraform output network_id is empty"
  fi

  APP_CONN=$(terraform output -raw app_connection 2>/dev/null)
  if [ -n "$APP_CONN" ]; then
    pass "terraform output app_connection is non-empty"
  else
    fail "terraform output app_connection is empty"
  fi

  DB_ENDPOINT=$(terraform output -raw db_endpoint 2>/dev/null)
  if [ -n "$DB_ENDPOINT" ]; then
    pass "terraform output db_endpoint is non-empty"
  else
    fail "terraform output db_endpoint is empty"
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform not found — skipping output checks"
fi

# Check 17: main.tf contains "module.network.network_id" (output chaining)
if grep -q "module\.network\.network_id" main.tf; then
  pass "main.tf uses module.network.network_id (output chaining pattern)"
else
  fail "main.tf does not contain 'module.network.network_id' — output chaining not found"
fi

# Check 18: main.tf contains "module.app.app_id" (output chaining)
if grep -q "module\.app\.app_id" main.tf; then
  pass "main.tf uses module.app.app_id (output chaining pattern)"
else
  fail "main.tf does not contain 'module.app.app_id' — output chaining not found"
fi

echo ""
echo "Results: ${PASS} passed / ${FAIL} failed"

if [ "$FAIL" -eq 0 ]; then
  exit 0
else
  exit 1
fi
