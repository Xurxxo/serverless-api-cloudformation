#!/bin/bash

set -e

STACK_NAME=${1:-serverless-api}
REGION=${AWS_DEFAULT_REGION:-us-east-1}

echo "WARNING: This will delete all resources including the DynamoDB table and data."
echo ""
read -p "Are you sure? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Cancelled"
    exit 0
fi

echo ""
echo "Deleting stack ${STACK_NAME}..."

aws cloudformation delete-stack \
    --stack-name ${STACK_NAME} \
    --region ${REGION}

echo "Waiting for deletion..."
aws cloudformation wait stack-delete-complete \
    --stack-name ${STACK_NAME} \
    --region ${REGION}

echo ""
echo "Stack deleted successfully"
