#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
PASS=0; FAIL=0
pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; ((PASS++)); }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; ((FAIL++)); }

echo -e "${BLUE}=================================================${NC}"
echo -e "${BLUE}  Lab 05: Count & Conditionals — Grade Check     ${NC}"
echo -e "${BLUE}=================================================${NC}"
echo ""

# Sanity check
if [ ! -f "main.tf" ]; then
  echo -e "${RED}ERROR: main.tf not found in current directory.${NC}"
  echo -e "${YELLOW}Please run this script from the lab-05 directory:${NC}"
  echo "  cd /path/to/lab-05 && bash grade.sh"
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

# Check 3: output/file-0.txt exists
if [ -f "output/file-0.txt" ]; then
  pass "output/file-0.txt exists"
else
  fail "output/file-0.txt not found — run: terraform apply"
fi

# Check 4: output/file-1.txt exists
if [ -f "output/file-1.txt" ]; then
  pass "output/file-1.txt exists"
else
  fail "output/file-1.txt not found — run: terraform apply"
fi

# Check 5: output/file-2.txt exists
if [ -f "output/file-2.txt" ]; then
  pass "output/file-2.txt exists"
else
  fail "output/file-2.txt not found — run: terraform apply"
fi

# Check 6: output/manifest.txt exists
if [ -f "output/manifest.txt" ]; then
  pass "output/manifest.txt exists"
else
  fail "output/manifest.txt not found — run: terraform apply"
fi

# Check 7: output/file-0.txt content contains "file-0"
if [ -f "output/file-0.txt" ]; then
  if grep -q "file-0" output/file-0.txt; then
    pass "output/file-0.txt content contains \"file-0\""
  else
    fail "output/file-0.txt does not contain \"file-0\""
  fi
else
  fail "output/file-0.txt content check skipped (file not found)"
fi

# Check 8: output/manifest.txt contains "Numbered files created: 3"
if [ -f "output/manifest.txt" ]; then
  if grep -q "Numbered files created: 3" output/manifest.txt; then
    pass "output/manifest.txt contains \"Numbered files created: 3\""
  else
    fail "output/manifest.txt does not contain \"Numbered files created: 3\" — ensure default file_count=3 was used"
  fi
else
  fail "output/manifest.txt content check skipped (file not found)"
fi

# Terraform output checks
if command -v terraform &>/dev/null; then
  FILE_COUNT=$(terraform output -raw file_count 2>/dev/null)
  if [ "$FILE_COUNT" = "3" ]; then
    pass "terraform output file_count returns \"3\" (default value)"
  else
    fail "terraform output file_count expected \"3\", got: \"$FILE_COUNT\""
  fi

  EXTRA_CREATED=$(terraform output -raw extra_file_created 2>/dev/null)
  if [ "$EXTRA_CREATED" = "false" ]; then
    pass "terraform output extra_file_created returns \"false\" (default value)"
  else
    fail "terraform output extra_file_created expected \"false\", got: \"$EXTRA_CREATED\""
  fi
else
  echo -e "${YELLOW}⚠ SKIP${NC}: terraform command not available — skipping output checks"
fi

echo ""
echo -e "${BLUE}=================================================${NC}"
echo "Results: ${PASS} passed / ${FAIL} failed"
echo -e "${BLUE}=================================================${NC}"

if [ "$FAIL" -eq 0 ]; then
  echo -e "${GREEN}All checks passed! Lab 05 complete.${NC}"
  exit 0
else
  echo -e "${RED}Some checks failed. Review the output above.${NC}"
  exit 1
fi
