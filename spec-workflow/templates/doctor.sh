#!/usr/bin/env bash
set -uo pipefail

# scripts/doctor.sh - Development environment diagnostics
# Checks the prerequisites and produces structured output readable by
# a human and interpretable by an LLM agent.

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

# ─── Check: GitHub CLI ───────────────────────

check_github_cli() {
  local context="PR creation and GitHub management"
  local fix="gh auth login"

  if ! command -v gh &>/dev/null; then
    print_check "FAIL" "github_cli" "gh not found" "$context" "brew install gh"
    return
  fi

  if gh auth status &>/dev/null; then
    print_check "OK" "github_cli" "GitHub CLI authenticated" "$context" "$fix"
  else
    print_check "FAIL" "github_cli" "GitHub CLI not authenticated" "$context" "$fix"
  fi
}

# ─── Add project-specific checks here ──

# Examples to adapt to the stack:
#
# check_database() {
#   local context="Required for integration tests"
#   local fix="docker compose up -d"
#   if pg_isready -h localhost -p ${DATABASE_PORT:-5432} &>/dev/null; then
#     print_check "OK" "postgresql" "PostgreSQL reachable" "$context" "$fix"
#   else
#     print_check "FAIL" "postgresql" "PostgreSQL unreachable" "$context" "$fix"
#   fi
# }
#
# check_compilation() {
#   local context="Code must compile without warnings"
#   local fix="mix compile --warnings-as-errors"
#   if mix compile --warnings-as-errors &>/dev/null 2>&1; then
#     print_check "OK" "compilation" "Clean compilation" "$context" "$fix"
#   else
#     print_check "FAIL" "compilation" "Compilation with errors or warnings" "$context" "$fix"
#   fi
# }

# ─── Main ────────────────────────────────────

echo ""
echo "Doctor - Environment diagnostics"
echo "══════════════════════════════════════════════"
echo ""

check_github_cli
# Call the additional checks here:
# check_database
# check_compilation

exit $has_failure
