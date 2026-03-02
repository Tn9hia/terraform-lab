#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
PASS=0; FAIL=0
pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; ((PASS++)); }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; ((FAIL++)); }

echo -e "${BLUE}=== Lab 11: TLS Certificates ===${NC}"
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

# Check 3: output/ca.key exists
if [ -f "output/ca.key" ]; then
  pass "output/ca.key exists"
else
  fail "output/ca.key not found"
fi

# Check 4: output/ca.crt exists
if [ -f "output/ca.crt" ]; then
  pass "output/ca.crt exists"
else
  fail "output/ca.crt not found"
fi

# Check 5: output/server.key exists
if [ -f "output/server.key" ]; then
  pass "output/server.key exists"
else
  fail "output/server.key not found"
fi

# Check 6: output/server.csr exists
if [ -f "output/server.csr" ]; then
  pass "output/server.csr exists"
else
  fail "output/server.csr not found"
fi

# Check 7: output/server.crt exists
if [ -f "output/server.crt" ]; then
  pass "output/server.crt exists"
else
  fail "output/server.crt not found"
fi

# Check 8: output/ca.crt starts with PEM header
if [ -f "output/ca.crt" ]; then
  FIRST_LINE=$(head -1 output/ca.crt)
  if echo "$FIRST_LINE" | grep -q "BEGIN CERTIFICATE"; then
    pass "output/ca.crt contains valid PEM certificate header"
  else
    fail "output/ca.crt does not start with '-----BEGIN CERTIFICATE-----'"
  fi
else
  fail "output/ca.crt missing — cannot check PEM header"
fi

# Check 9: output/server.crt starts with PEM header
if [ -f "output/server.crt" ]; then
  FIRST_LINE=$(head -1 output/server.crt)
  if echo "$FIRST_LINE" | grep -q "BEGIN CERTIFICATE"; then
    pass "output/server.crt contains valid PEM certificate header"
  else
    fail "output/server.crt does not start with '-----BEGIN CERTIFICATE-----'"
  fi
else
  fail "output/server.crt missing — cannot check PEM header"
fi

# Check 10: output/ca.key contains PRIVATE KEY
if [ -f "output/ca.key" ]; then
  if grep -q "PRIVATE KEY" output/ca.key; then
    pass "output/ca.key contains PRIVATE KEY marker"
  else
    fail "output/ca.key does not contain 'PRIVATE KEY'"
  fi
else
  fail "output/ca.key missing — cannot check key content"
fi

# Check 11 & 12: terraform state checks (if terraform available)
if command -v terraform &>/dev/null; then
  STATE_LIST=$(terraform state list 2>/dev/null)

  if echo "$STATE_LIST" | grep -q "tls_private_key.ca_key"; then
    pass "terraform state contains tls_private_key.ca_key"
  else
    fail "tls_private_key.ca_key not found in terraform state"
  fi

  if echo "$STATE_LIST" | grep -q "tls_locally_signed_cert.server_cert"; then
    pass "terraform state contains tls_locally_signed_cert.server_cert"
  else
    fail "tls_locally_signed_cert.server_cert not found in terraform state"
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform not found — skipping state list checks"
fi

# Check 13: openssl can parse ca.crt (if openssl available)
if command -v openssl &>/dev/null; then
  if [ -f "output/ca.crt" ]; then
    if openssl x509 -in output/ca.crt -noout -subject &>/dev/null; then
      pass "openssl can parse output/ca.crt (valid X.509 certificate)"
    else
      fail "openssl could not parse output/ca.crt"
    fi
  else
    fail "output/ca.crt missing — cannot run openssl check"
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: openssl not found — skipping certificate verification"
fi

echo ""
echo "Results: ${PASS} passed / ${FAIL} failed"

if [ "$FAIL" -eq 0 ]; then
  exit 0
else
  exit 1
fi
