#!/usr/bin/env bash
# check-env.sh — verify the State of Confusion toolchain.
#
# Ten checks. Each prints PASS, FAIL, or SKIP with one line saying why.
# Exits non-zero if any check fails. Run from anywhere; it does not need
# LocalStack running for the toolchain checks, but checks 8 and 9 do need
# it up, and say so plainly when it is not.

set -u

PASS=0
FAIL=0
SKIP=0

check() {
  local name="$1" result="$2" detail="$3"
  case "$result" in
    PASS) PASS=$((PASS + 1)); printf 'PASS  %s — %s\n' "$name" "$detail" ;;
    FAIL) FAIL=$((FAIL + 1)); printf 'FAIL  %s — %s\n' "$name" "$detail" ;;
    SKIP) SKIP=$((SKIP + 1)); printf 'SKIP  %s — %s\n' "$name" "$detail" ;;
  esac
}

version_gte() {
  # version_gte <have> <want> — true if have >= want (dotted numbers).
  [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -n1)" = "$2" ]
}

# 1. Terraform is installed and new enough.
if command -v terraform >/dev/null 2>&1; then
  TF_VERSION="$(terraform version -json 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin)["terraform_version"])' 2>/dev/null || terraform version | head -n1 | awk '{print $2}' | tr -d 'v')"
  if version_gte "$TF_VERSION" "1.17.0"; then
    check "terraform >= 1.17.0" PASS "found $TF_VERSION"
  else
    check "terraform >= 1.17.0" FAIL "found $TF_VERSION, need 1.17.2 — see Lab 00 step 1"
  fi
else
  check "terraform >= 1.17.0" FAIL "not found on PATH — see Lab 00 step 1"
fi

# 2. Docker CLI is installed.
if command -v docker >/dev/null 2>&1; then
  check "docker CLI" PASS "$(docker --version)"
else
  check "docker CLI" FAIL "not found on PATH — install Docker Engine"
fi

# 3. Docker daemon answers.
if docker info >/dev/null 2>&1; then
  check "docker daemon" PASS "daemon answers"
else
  check "docker daemon" FAIL "daemon does not answer — start Docker (on Linux, check the docker group)"
fi

# 4. AWS CLI v2 is installed.
if command -v aws >/dev/null 2>&1; then
  AWS_VERSION="$(aws --version 2>&1)"
  case "$AWS_VERSION" in
    *aws-cli/2.*) check "aws CLI v2" PASS "$AWS_VERSION" ;;
    *) check "aws CLI v2" FAIL "found $AWS_VERSION — these labs need AWS CLI v2" ;;
  esac
else
  check "aws CLI v2" FAIL "not found on PATH — install AWS CLI v2"
fi

# 5. Git is installed.
if command -v git >/dev/null 2>&1; then
  check "git" PASS "$(git --version)"
else
  check "git" FAIL "not found on PATH — install Git"
fi

# 6. LocalStack auth token is set.
if [ -n "${LOCALSTACK_AUTH_TOKEN:-}" ]; then
  check "LOCALSTACK_AUTH_TOKEN" PASS "set (value hidden)"
else
  check "LOCALSTACK_AUTH_TOKEN" FAIL "not set — create a free account at localstack.cloud and export it"
fi

# 7. LocalStack image is available locally.
if docker image inspect localstack/localstack:2026.11.1 >/dev/null 2>&1; then
  check "localstack image" PASS "localstack/localstack:2026.11.1 present"
else
  check "localstack image" FAIL "not present — run: docker pull localstack/localstack:2026.11.1"
fi

# 8. LocalStack is running and healthy.
if curl -fsS --max-time 5 http://localhost:4566/_localstack/health >/dev/null 2>&1; then
  check "localstack running" PASS "health endpoint answers on :4566"
else
  check "localstack running" FAIL "nothing answers on :4566 — start it with the docker run command in Lab 00 step 5"
fi

# 9. The AWS endpoint answers through the AWS CLI.
if curl -fsS --max-time 5 http://localhost:4566/_localstack/health >/dev/null 2>&1; then
  if AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1 \
      aws --endpoint-url http://localhost:4566 sts get-caller-identity >/dev/null 2>&1; then
    check "aws endpoint" PASS "sts get-caller-identity answers via LocalStack"
  else
    check "aws endpoint" FAIL "the CLI cannot reach LocalStack — check the container logs: docker logs localstack"
  fi
else
  check "aws endpoint" SKIP "LocalStack is not running, so this check cannot run"
fi

# 10. Python 3.11+ is present (used by Checkov in Lab 05).
if command -v python3 >/dev/null 2>&1; then
  PY_VERSION="$(python3 --version 2>&1 | awk '{print $2}')"
  if version_gte "$PY_VERSION" "3.11"; then
    check "python3 >= 3.11" PASS "found $PY_VERSION"
  else
    check "python3 >= 3.11" FAIL "found $PY_VERSION — Checkov in Lab 05 needs 3.11+"
  fi
else
  check "python3 >= 3.11" FAIL "python3 not found on PATH"
fi

echo
echo "Result: $PASS passed, $FAIL failed, $SKIP skipped."
if [ "$FAIL" -gt 0 ]; then
  echo "Fix the FAIL items above, then run this script again."
  exit 1
fi
echo "All checks passed — you are ready for Lab 01."
