#!/bin/bash

set -e

STACK_NAME="serverless-api"
TEMPLATE_FILE="template.yaml"
REGION=${AWS_DEFAULT_REGION:-us-east-1}
ENVIRONMENT=${ENVIRONMENT:-prod}

echo "Deploying serverless API to AWS..."
echo ""

if ! command -v aws &> /dev/null; then
    echo "Error: AWS CLI not found. Please install it first."
    exit 1
fi

echo "Validating CloudFormation template..."
aws cloudformation validate-template --template-body file://${TEMPLATE_FILE} > /dev/null

if aws cloudformation describe-stacks --stack-name ${STACK_NAME} --region ${REGION} &> /dev/null; then
    echo "Stack exists. Updating..."
    ACTION="update"
else
    echo "Creating new stack..."
    ACTION="create"
fi

echo ""
if [ "$ACTION" = "create" ]; then
    aws cloudformation create-stack \
        --stack-name ${STACK_NAME} \
        --template-body file://${TEMPLATE_FILE} \
        --parameters ParameterKey=Environment,ParameterValue=${ENVIRONMENT} \
        --capabilities CAPABILITY_NAMED_IAM \
        --region ${REGION}
    
    echo "Waiting for stack creation..."
    aws cloudformation wait stack-create-complete \
        --stack-name ${STACK_NAME} \
        --region ${REGION}
else
    aws cloudformation update-stack \
        --stack-name ${STACK_NAME} \
        --template-body file://${TEMPLATE_FILE} \
        --parameters ParameterKey=Environment,ParameterValue=${ENVIRONMENT} \
        --capabilities CAPABILITY_NAMED_IAM \
        --region ${STACK_NAME} || echo "No updates needed"
    
    aws cloudformation wait stack-update-complete \
        --stack-name ${STACK_NAME} \
        --region ${REGION} 2>/dev/null || true
fi

echo ""
echo "Deployment complete!"
echo ""

API_URL=$(aws cloudformation describe-stacks \
    --stack-name ${STACK_NAME} \
    --region ${REGION} \
    --query 'Stacks[0].Outputs[?OutputKey==`ApiUrl`].OutputValue' \
    --output text)

echo "API URL: ${API_URL}"
echo ""
echo "Test it with: curl ${API_URL}/items"
echo ""
