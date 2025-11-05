# Serverless REST API - AWS CloudFormation

A fully serverless REST API built with AWS Lambda, API Gateway, and DynamoDB. Infrastructure is defined entirely in CloudFormation for easy deployment and management.

## Overview

This project implements a simple CRUD API for managing items. The entire infrastructure is serverless, meaning there are no servers to manage, and it scales automatically based on demand.

**Tech Stack:**
- AWS Lambda (Python 3.11)
- API Gateway (REST API)
- DynamoDB (NoSQL database)
- CloudFormation (Infrastructure as Code)
- CloudWatch (Logs and metrics)

## Architecture

The API uses a standard serverless architecture pattern:

```
Client Request
    ↓
API Gateway (REST endpoints)
    ↓
Lambda Functions (Business logic)
    ↓
DynamoDB (Data storage)
```

Each Lambda function handles a specific operation (create, read, update, delete), and API Gateway routes requests to the appropriate function.

## Project Structure

```
├── template.yaml              # CloudFormation template
├── lambda/
│   ├── create_item.py        # POST /items
│   ├── get_item.py           # GET /items/{id}
│   ├── list_items.py         # GET /items
│   ├── update_item.py        # PUT /items/{id}
│   └── delete_item.py        # DELETE /items/{id}
├── scripts/
│   ├── deploy.sh             # Deployment automation
│   ├── test-api.sh           # API testing script
│   └── cleanup.sh            # Resource cleanup
└── examples/
    └── api-requests.http     # Example requests
```

## Prerequisites

- AWS CLI installed and configured
- AWS account with appropriate permissions
- Basic understanding of CloudFormation and serverless architecture

## Quick Start

### Deploy the stack:

```bash
./scripts/deploy.sh
```

The script will validate the template, create the CloudFormation stack, and deploy all resources. Deployment takes about 5-10 minutes.

### Test the API:

```bash
./scripts/test-api.sh
```

This runs a complete test suite covering all CRUD operations.

### Get your API URL:

```bash
aws cloudformation describe-stacks \
  --stack-name serverless-api \
  --query 'Stacks[0].Outputs[?OutputKey==`ApiUrl`].OutputValue' \
  --output text
```

## API Endpoints

All endpoints accept and return JSON.

**Create Item**
```bash
POST /items
Content-Type: application/json

{
  "name": "Product Name",
  "price": 29.99,
  "category": "electronics"
}
```

**List Items**
```bash
GET /items
```

**Get Item**
```bash
GET /items/{id}
```

**Update Item**
```bash
PUT /items/{id}
Content-Type: application/json

{
  "name": "Updated Name",
  "price": 39.99
}
```

**Delete Item**
```bash
DELETE /items/{id}
```

## Example Usage

```bash
# Set your API URL
API_URL="https://your-api-id.execute-api.us-east-1.amazonaws.com/prod"

# Create an item
curl -X POST $API_URL/items \
  -H "Content-Type: application/json" \
  -d '{"name":"Laptop","price":999.99,"category":"electronics"}'

# List all items
curl $API_URL/items

# Get specific item
curl $API_URL/items/abc-123

# Update item
curl -X PUT $API_URL/items/abc-123 \
  -H "Content-Type: application/json" \
  -d '{"name":"Gaming Laptop","price":1299.99}'

# Delete item
curl -X DELETE $API_URL/items/abc-123
```

## Configuration

You can modify the CloudFormation parameters in `template.yaml`:

- **ProjectName**: Base name for resources (default: serverless-api)
- **Environment**: Environment name (dev, staging, prod)

Lambda settings can be adjusted:
- Memory: 256 MB (can be increased for better performance)
- Timeout: 30 seconds
- Runtime: Python 3.11

DynamoDB is configured with on-demand pricing for automatic scaling.

## Cost Estimate

For moderate traffic (around 100K requests/month):

- API Gateway: ~$0.35
- Lambda: ~$0.20
- DynamoDB: ~$1.25
- CloudWatch: ~$0.50

**Total: Around $2-3/month**

First year AWS Free Tier provides:
- 1 million Lambda requests/month
- 1 million API Gateway requests/month
- 25 GB DynamoDB storage

## Monitoring

View Lambda logs:
```bash
aws logs tail /aws/lambda/serverless-api-CreateItem --follow
```

View all stack resources:
```bash
aws cloudformation describe-stack-resources --stack-name serverless-api
```

Check API Gateway metrics in CloudWatch console for request counts, latency, and error rates.

## Cleanup

To delete all resources:

```bash
./scripts/cleanup.sh
```

Or manually:
```bash
aws cloudformation delete-stack --stack-name serverless-api
```

Note: This will delete the DynamoDB table and all data.

## Development

The Lambda functions are embedded in the CloudFormation template for simplicity. For larger projects, you might want to:

- Store Lambda code in separate files and package them
- Use Lambda layers for shared dependencies
- Implement CI/CD with CodePipeline or GitHub Actions
- Add API authentication with Cognito or API keys

## Security

- API Gateway uses HTTPS by default
- Lambda functions have minimal IAM permissions
- DynamoDB encryption at rest is enabled
- All resources are tagged for governance

## Troubleshooting

**Stack creation fails:**
Check CloudFormation events:
```bash
aws cloudformation describe-stack-events --stack-name serverless-api
```

**API returns 500 errors:**
Check Lambda logs for the specific function:
```bash
aws logs tail /aws/lambda/serverless-api-CreateItem
```

**CORS issues:**
The API is configured to allow all origins. For production, restrict CORS to specific domains in the template.

## License

MIT License - see LICENSE file for details.

## Author

Xurxo

AWS Certified Cloud Practitioner  
AWS Certified Solutions Architect - Associate  
HashiCorp Certified: Terraform Associate
