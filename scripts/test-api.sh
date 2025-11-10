#!/bin/bash

set -e

STACK_NAME="serverless-api"
REGION=${AWS_DEFAULT_REGION:-us-east-1}

echo "Testing serverless API..."
echo ""

API_URL=$(aws cloudformation describe-stacks \
    --stack-name ${STACK_NAME} \
    --region ${REGION} \
    --query 'Stacks[0].Outputs[?OutputKey==`ApiUrl`].OutputValue' \
    --output text 2>/dev/null)

if [ -z "$API_URL" ]; then
    echo "Error: Could not get API URL. Make sure the stack is deployed."
    exit 1
fi

echo "API URL: ${API_URL}"
echo ""

echo "Creating item..."
CREATE_RESPONSE=$(curl -s -X POST ${API_URL}/items \
    -H "Content-Type: application/json" \
    -d '{"name":"Test Product","price":29.99,"category":"electronics"}')

echo "$CREATE_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$CREATE_RESPONSE"
ITEM_ID=$(echo "$CREATE_RESPONSE" | python3 -c "import sys, json; print(json.load(sys.stdin)['id'])" 2>/dev/null)

if [ -z "$ITEM_ID" ]; then
    echo "Failed to create item"
    exit 1
fi

echo ""
sleep 1

echo "Listing items..."
curl -s ${API_URL}/items | python3 -m json.tool
echo ""
sleep 1

echo "Getting item ${ITEM_ID}..."
curl -s ${API_URL}/items/${ITEM_ID} | python3 -m json.tool
echo ""
sleep 1

echo "Updating item..."
curl -s -X PUT ${API_URL}/items/${ITEM_ID} \
    -H "Content-Type: application/json" \
    -d '{"name":"Updated Product","price":39.99}' | python3 -m json.tool
echo ""
sleep 1

echo "Deleting item..."
curl -s -X DELETE ${API_URL}/items/${ITEM_ID} | python3 -m json.tool
echo ""

echo "All tests completed successfully!"
