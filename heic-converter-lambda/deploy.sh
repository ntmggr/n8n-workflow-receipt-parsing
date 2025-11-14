#!/bin/bash

# Quick deployment script for HEIC Converter Lambda

set -e

FUNCTION_NAME="heic-converter"
REGION="${AWS_REGION:-us-east-1}"
RUNTIME="python3.11"
MEMORY_SIZE=512
TIMEOUT=30

echo "🚀 Deploying HEIC to JPEG Converter Lambda Function"
echo "=================================================="

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI not found. Please install it first."
    exit 1
fi

# Check if role exists or create it
ROLE_NAME="lambda-heic-converter-role"
ROLE_ARN=$(aws iam get-role --role-name "$ROLE_NAME" --query 'Role.Arn' --output text 2>/dev/null || echo "")

if [ -z "$ROLE_ARN" ]; then
    echo "📝 Creating IAM role..."

    cat > trust-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "lambda.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

    ROLE_ARN=$(aws iam create-role \
        --role-name "$ROLE_NAME" \
        --assume-role-policy-document file://trust-policy.json \
        --query 'Role.Arn' \
        --output text)

    # Attach basic execution policy
    aws iam attach-role-policy \
        --role-name "$ROLE_NAME" \
        --policy-arn "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"

    echo "✅ IAM role created: $ROLE_ARN"
    echo "⏳ Waiting 10 seconds for role to propagate..."
    sleep 10

    rm trust-policy.json
else
    echo "✅ Using existing IAM role: $ROLE_ARN"
fi

# Create deployment package
echo "📦 Creating deployment package..."
mkdir -p package
pip install -r requirements.txt -t package/ --quiet
cp index.py package/
cd package
zip -r ../heic-converter.zip . > /dev/null
cd ..
rm -rf package

echo "✅ Deployment package created"

# Check if function exists
FUNCTION_EXISTS=$(aws lambda get-function --function-name "$FUNCTION_NAME" --region "$REGION" 2>/dev/null || echo "")

if [ -n "$FUNCTION_EXISTS" ]; then
    echo "📝 Updating existing function..."
    aws lambda update-function-code \
        --function-name "$FUNCTION_NAME" \
        --zip-file fileb://heic-converter.zip \
        --region "$REGION" > /dev/null

    echo "✅ Function code updated"
else
    echo "📝 Creating new function..."
    aws lambda create-function \
        --function-name "$FUNCTION_NAME" \
        --runtime "$RUNTIME" \
        --role "$ROLE_ARN" \
        --handler index.lambda_handler \
        --zip-file fileb://heic-converter.zip \
        --timeout "$TIMEOUT" \
        --memory-size "$MEMORY_SIZE" \
        --region "$REGION" > /dev/null

    echo "✅ Function created"
fi

# Check if Function URL exists
FUNCTION_URL=$(aws lambda get-function-url-config --function-name "$FUNCTION_NAME" --region "$REGION" --query 'FunctionUrl' --output text 2>/dev/null || echo "")

if [ -z "$FUNCTION_URL" ]; then
    echo "📝 Creating Function URL..."
    FUNCTION_URL=$(aws lambda create-function-url-config \
        --function-name "$FUNCTION_NAME" \
        --auth-type NONE \
        --cors '{
          "AllowOrigins": ["*"],
          "AllowMethods": ["POST"],
          "AllowHeaders": ["Content-Type"],
          "MaxAge": 86400
        }' \
        --region "$REGION" \
        --query 'FunctionUrl' \
        --output text)

    # Add public access permission
    aws lambda add-permission \
        --function-name "$FUNCTION_NAME" \
        --statement-id FunctionURLAllowPublicAccess \
        --action lambda:InvokeFunctionUrl \
        --principal "*" \
        --function-url-auth-type NONE \
        --region "$REGION" > /dev/null 2>&1 || true

    echo "✅ Function URL created"
else
    echo "✅ Function URL already exists"
fi

# Clean up
rm heic-converter.zip

echo ""
echo "=================================================="
echo "✅ Deployment Complete!"
echo "=================================================="
echo ""
echo "📌 Function URL: $FUNCTION_URL"
echo ""
echo "🔧 Next Steps:"
echo "1. Add this to your n8n environment variables:"
echo "   HEIC_CONVERTER_URL=$FUNCTION_URL"
echo ""
echo "2. Test the function:"
echo "   curl -X POST -H 'Content-Type: application/octet-stream' \\"
echo "        --data-binary '@test.heic' \\"
echo "        $FUNCTION_URL -o converted.jpg"
echo ""
echo "3. Import the updated workflow.json in n8n"
echo ""
