#!/bin/bash
# grade-all.sh — Run all lab grade scripts and display a scoreboard

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERBOSE="${VERBOSE:-0}"

declare -a LAB_RESULTS
declare -a LAB_STATUSES
declare -a LAB_NAMES
TOTAL_PASS=0
TOTAL_FAIL=0
TOTAL_SKIP=0

print_header() {
  echo -e "${BLUE}${BOLD}"
  echo "╔══════════════════════════════════════════════════╗"
  echo "║        Terraform Labs — Grade All                ║"
  echo "╚══════════════════════════════════════════════════╝"
  echo -e "${NC}"
}

print_separator() {
  echo -e "${DIM}──────────────────────────────────────────────────${NC}"
}

grade_lab() {
  local lab_num="$1"
  local lab_dir="${SCRIPT_DIR}/lab-${lab_num}"
  local lab_name="Lab ${lab_num}"

  LAB_NAMES+=("$lab_name")

  if [ ! -d "$lab_dir" ]; then
    LAB_RESULTS+=("${lab_name}: directory not found")
    LAB_STATUSES+=("skip")
    ((TOTAL_SKIP++))
    echo -e "${YELLOW}⊘ ${lab_name}${NC} — directory not found"
    return
  fi

  if [ ! -f "${lab_dir}/grade.sh" ]; then
    LAB_RESULTS+=("${lab_name}: grade.sh missing")
    LAB_STATUSES+=("skip")
    ((TOTAL_SKIP++))
    echo -e "${YELLOW}⊘ ${lab_name}${NC} — grade.sh not found"
    return
  fi

  local tmp_output
  tmp_output=$(mktemp)

  if [ "$VERBOSE" = "1" ]; then
    echo -e "${BLUE}─── ${lab_name} ───${NC}"
    (cd "$lab_dir" && bash grade.sh 2>&1) | tee "$tmp_output"
    local exit_code=${PIPESTATUS[0]}
  else
    (cd "$lab_dir" && bash grade.sh > "$tmp_output" 2>&1)
    local exit_code=$?
  fi

  if [ "$exit_code" -eq 0 ]; then
    local pass_count
    pass_count=$(grep -c "PASS" "$tmp_output" 2>/dev/null || echo "0")
    LAB_RESULTS+=("${lab_name}: PASSED (${pass_count} checks)")
    LAB_STATUSES+=("pass")
    ((TOTAL_PASS++))
    if [ "$VERBOSE" != "1" ]; then
      echo -e "${GREEN}✓ ${lab_name} PASSED${NC} ${DIM}(${pass_count} checks)${NC}"
    fi
  else
    local fail_count
    fail_count=$(grep -c "FAIL" "$tmp_output" 2>/dev/null || echo "?")
    LAB_RESULTS+=("${lab_name}: FAILED (${fail_count} checks failed)")
    LAB_STATUSES+=("fail")
    ((TOTAL_FAIL++))
    if [ "$VERBOSE" != "1" ]; then
      echo -e "${RED}✗ ${lab_name} FAILED${NC} ${DIM}(${fail_count} checks failed — run grade.sh in lab dir for details)${NC}"
    fi
  fi

  rm -f "$tmp_output"

  if [ "$VERBOSE" = "1" ]; then
    print_separator
  fi
}

print_scoreboard() {
  echo ""
  echo -e "${BLUE}${BOLD}"
  echo "╔══════════════════════════════════════════════════╗"
  echo "║                  SCOREBOARD                      ║"
  echo "╚══════════════════════════════════════════════════╝"
  echo -e "${NC}"

  for i in "${!LAB_RESULTS[@]}"; do
    local result="${LAB_RESULTS[$i]}"
    local status="${LAB_STATUSES[$i]}"
    case "$status" in
      pass) echo -e "  ${GREEN}✓${NC} ${result}" ;;
      fail) echo -e "  ${RED}✗${NC} ${result}" ;;
      skip) echo -e "  ${YELLOW}⊘${NC} ${result}" ;;
    esac
  done

  local total=$((TOTAL_PASS + TOTAL_FAIL))
  echo ""
  print_separator

  if [ "$total" -eq 0 ]; then
    echo -e "${YELLOW}No labs graded yet. Run 'terraform apply' in each lab first.${NC}"
    return 1
  fi

  local pct=$(( TOTAL_PASS * 100 / (total > 0 ? total : 1) ))
  echo -e "  Score: ${GREEN}${BOLD}${TOTAL_PASS}${NC} / ${total} labs passed ${DIM}(${pct}%)${NC}"
  [ "$TOTAL_SKIP" -gt 0 ] && echo -e "  ${YELLOW}Skipped: ${TOTAL_SKIP}${NC} (directories/scripts missing)"
  echo ""

  if [ "$TOTAL_FAIL" -eq 0 ] && [ "$TOTAL_PASS" -ge 15 ]; then
    echo -e "${GREEN}${BOLD}🎉 PERFECT SCORE! All 15 labs complete! You are a Terraform pro!${NC}"
  elif [ "$TOTAL_PASS" -ge 12 ]; then
    echo -e "${GREEN}${BOLD}🌟 Excellent! Almost there — just a few more labs to go!${NC}"
  elif [ "$TOTAL_PASS" -ge 8 ]; then
    echo -e "${GREEN}Great progress! You are well on your way!${NC}"
  elif [ "$TOTAL_PASS" -ge 4 ]; then
    echo -e "${YELLOW}Good start! Keep working through the labs.${NC}"
  else
    echo -e "${YELLOW}Just getting started — complete each lab then run grade.sh.${NC}"
  fi

  echo ""
  echo -e "${DIM}Tip: Run ${NC}VERBOSE=1 bash grade-all.sh${DIM} for full check output${NC}"
  echo ""
}

# ── Main ────────────────────────────────────────────────────────────────────

print_header

echo "Grading all labs..."
echo ""

for num in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15; do
  grade_lab "$num"
done

print_scoreboard

if [ "$TOTAL_FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
