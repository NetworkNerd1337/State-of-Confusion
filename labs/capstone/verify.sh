#!/usr/bin/env bash
# verify.sh — prove the capstone environment exists, outside Terraform.
#
# Checks the VPC, both buckets, the DynamoDB table, and the IAM role
# with the AWS CLI, against LocalStack. Exits non-zero on the first
# failure. Run from the capstone directory after `terraform apply`.

set -u

ENDPOINT="--endpoint-url http://localhost:4566"
FAIL=0

check() {
  local name="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    echo "PASS  $name"
  else
    echo "FAIL  $name"
    FAIL=1
  fi
}

VPC_ID="$(terraform output -raw vpc_id 2>/dev/null)"
WEBSITE="$(terraform output -raw website_bucket 2>/dev/null)"
ASSETS="$(terraform output -raw assets_bucket 2>/dev/null)"
TABLE="$(terraform output -raw app_table 2>/dev/null)"
ROLE_ARN="$(terraform output -raw app_role_arn 2>/dev/null)"
ROLE_NAME="${ROLE_ARN##*/}"

check "VPC exists" aws $ENDPOINT ec2 describe-vpcs --vpc-ids "$VPC_ID"
check "website bucket exists" aws $ENDPOINT s3api head-bucket --bucket "$WEBSITE"
check "assets bucket exists" aws $ENDPOINT s3api head-bucket --bucket "$ASSETS"
check "DynamoDB table exists" aws $ENDPOINT dynamodb describe-table --table-name "$TABLE"
check "IAM role exists" aws $ENDPOINT iam get-role --role-name "$ROLE_NAME"

if [ "$FAIL" -ne 0 ]; then
  echo "Verification failed — see the FAIL lines above."
  exit 1
fi
echo "Capstone environment verified: VPC, two buckets, table, and role all exist."
