#!/usr/bin/env bash
set -uo pipefail

# scripts/check.sh - Code quality checks
# Same structured format as doctor.sh - absorbs the verbose output
# of the commands and only produces a compact summary.

if [ -f .env ]; then
  set -a
  source .env
  set +a
fi

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

has_failure=0

print_check() {
  local status="$1" id="$2" desc="$3" context="$4" fix="$5"

  if [ "$status" = "OK" ]; then
    printf "${GREEN}[OK]${NC}   %-14s %s\n" "$id" "$desc"
  else
    printf "${RED}[FAIL]${NC} %-14s %s\n" "$id" "$desc"
    has_failure=1
  fi
  printf "       context: %s\n" "$context"
  printf "       fix: %s\n\n" "$fix"
}

# ─── Add project-specific checks here ──

# Examples to adapt to the stack:
#
# Elixir/Phoenix:
# check_format() {
#   local context="Elixir code formatting"
#   local fix="mix format"
#   if mix format --check-formatted &>/dev/null 2>&1; then
#     print_check "OK" "format" "Code formatted" "$context" "$fix"
#   else
#     print_check "FAIL" "format" "Code not formatted" "$context" "$fix"
#   fi
# }
#
# check_compile() {
#   local context="Compilation without warnings"
#   local fix="mix compile --warnings-as-errors"
#   if mix compile --warnings-as-errors &>/dev/null 2>&1; then
#     print_check "OK" "compile" "Clean compilation" "$context" "$fix"
#   else
#     print_check "FAIL" "compile" "Compilation errors" "$context" "$fix"
#   fi
# }
#
# check_test() {
#   local context="Test suite"
#   local fix="mix test"
#   if mix test &>/dev/null 2>&1; then
#     print_check "OK" "test" "Tests pass" "$context" "$fix"
#   else
#     print_check "FAIL" "test" "Tests failing" "$context" "$fix"
#   fi
# }
#
# Node.js/TypeScript:
# check_format()  → npm run format -- --check
# check_compile() → npm run build
# check_test()    → npm test

# ─── Main ────────────────────────────────────

echo ""
echo "Quality checks"
echo "══════════════════════════════════════════════"
echo ""

# Call the checks here:
# check_format
# check_compile
# check_test

exit $has_failure
