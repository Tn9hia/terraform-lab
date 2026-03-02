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

echo -e "${BLUE}=== Lab 08: Data Sources ===${NC}"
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

# 3. existing-data/source.txt exists
if [ -f "existing-data/source.txt" ]; then
  pass "existing-data/source.txt exists (the pre-existing file Terraform reads)"
else
  fail "existing-data/source.txt missing — this file should exist before terraform runs"
fi

# 4. output/processed-output.txt exists
if [ -f "output/processed-output.txt" ]; then
  pass "output/processed-output.txt exists"
else
  fail "output/processed-output.txt missing — run: terraform apply"
fi

# 5. output/processed-metadata.txt exists
if [ -f "output/processed-metadata.txt" ]; then
  pass "output/processed-metadata.txt exists"
else
  fail "output/processed-metadata.txt missing — run: terraform apply"
fi

# 6. processed-output.txt contains "MD5:"
if [ -f "output/processed-output.txt" ]; then
  if grep -q "MD5:" "output/processed-output.txt"; then
    pass "output/processed-output.txt contains 'MD5:' (data source hash was used)"
  else
    fail "output/processed-output.txt does not contain 'MD5:'"
  fi
else
  fail "output/processed-output.txt missing — cannot check content"
fi

# 7. processed-output.txt contains "database_url="
if [ -f "output/processed-output.txt" ]; then
  if grep -q "database_url=" "output/processed-output.txt"; then
    pass "output/processed-output.txt contains 'database_url=' (source content was included)"
  else
    fail "output/processed-output.txt does not contain 'database_url=' — source content missing"
  fi
else
  fail "output/processed-output.txt missing — cannot check content"
fi

# 8. processed-metadata.txt contains "content_md5="
if [ -f "output/processed-metadata.txt" ]; then
  if grep -q "content_md5=" "output/processed-metadata.txt"; then
    pass "output/processed-metadata.txt contains 'content_md5='"
  else
    fail "output/processed-metadata.txt does not contain 'content_md5='"
  fi
else
  fail "output/processed-metadata.txt missing — cannot check content"
fi

# 9. main.tf contains data "local_file"
if grep -q 'data "local_file"' main.tf 2>/dev/null; then
  pass "main.tf contains data source block: data \"local_file\""
else
  fail "main.tf does not contain 'data \"local_file\"' — add a data source block"
fi

# 10. terraform output line_count is non-empty number
if command -v terraform &>/dev/null; then
  LINE_COUNT=$(terraform output -raw line_count 2>/dev/null)
  if [[ "$LINE_COUNT" =~ ^[0-9]+$ ]]; then
    pass "terraform output line_count returns a number: ${LINE_COUNT}"
  else
    fail "terraform output line_count did not return a number, got: '${LINE_COUNT}'"
  fi
else
  echo -e "${YELLOW}  SKIP${NC}: terraform not in PATH — skipping output check"
fi

echo ""
echo "Results: ${PASS} passed / ${FAIL} failed"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
