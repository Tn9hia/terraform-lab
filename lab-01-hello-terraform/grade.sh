#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
PASS=0; FAIL=0
pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; ((PASS++)); }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; ((FAIL++)); }

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Lab 01: Hello Terraform — Grade Check ${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Sanity check: must run from lab-01 directory
if [ ! -f "main.tf" ]; then
  echo -e "${RED}ERROR: main.tf not found in current directory.${NC}"
  echo -e "${YELLOW}Please run this script from the lab-01 directory:${NC}"
  echo "  cd /path/to/lab-01 && bash grade.sh"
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

# Check 3: output/hello.txt exists
if [ -f "output/hello.txt" ]; then
  pass "output/hello.txt exists"
else
  fail "output/hello.txt not found — run: terraform apply"
fi

# Check 4: output/hello.txt content is exactly "Hello, Terraform!"
if [ -f "output/hello.txt" ]; then
  CONTENT=$(cat output/hello.txt)
  if [ "$CONTENT" = "Hello, Terraform!" ]; then
    pass "output/hello.txt content is exactly \"Hello, Terraform!\""
  else
    fail "output/hello.txt content is incorrect. Got: \"$CONTENT\""
  fi
else
  fail "output/hello.txt content check skipped (file not found)"
fi

# Check 5: terraform output hello_file_path returns non-empty value
if command -v terraform &>/dev/null; then
  OUTPUT_PATH=$(terraform output -raw hello_file_path 2>/dev/null)
  if [ -n "$OUTPUT_PATH" ]; then
    pass "terraform output hello_file_path returns: $OUTPUT_PATH"
  else
    fail "terraform output hello_file_path returned empty — ensure terraform apply succeeded"
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform command not available — skipping output check"
fi

echo ""
echo -e "${BLUE}========================================${NC}"
echo "Results: ${PASS} passed / ${FAIL} failed"
echo -e "${BLUE}========================================${NC}"

if [ "$FAIL" -eq 0 ]; then
  echo -e "${GREEN}All checks passed! Lab 01 complete.${NC}"
  exit 0
else
  echo -e "${RED}Some checks failed. Review the output above.${NC}"
  exit 1
fi
