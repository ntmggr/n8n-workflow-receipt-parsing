# HEIC to JPEG Converter - AWS Lambda Function

This Lambda function converts HEIC/HEIF images to JPEG format for AWS Textract processing.

## Deployment Options

### Option 1: Quick Deploy with AWS SAM (Recommended)

1. **Install AWS SAM CLI:**

   ```bash
   # macOS
   brew install aws-sam-cli

   # Linux/Windows - see https://docs.aws.amazon.com/serverless-application-model/latest/developerguide/install-sam-cli.html
   ```

2. **Deploy the function:**

   ```bash
   cd heic-converter-lambda
   sam init --runtime python3.11 --name heic-converter
   cp index.py heic-converter/
   cp requirements.txt heic-converter/
   cd heic-converter
   sam build
   sam deploy --guided
   ```

3. **Get the Function URL:**

   ```bash
   aws lambda get-function-url-config --function-name heic-converter
   ```

4. **Set in n8n:**
   - Add environment variable: `HEIC_CONVERTER_URL=<your-lambda-url>`

### Option 2: Manual Deployment

1. **Create deployment package:**

   ```bash
   cd heic-converter-lambda
   mkdir package
   pip install -r requirements.txt -t package/
   cp index.py package/
   cd package
   zip -r ../heic-converter.zip .
   cd ..
   ```

2. **Create Lambda function:**

   ```bash
   aws lambda create-function \
     --function-name heic-converter \
     --runtime python3.11 \
     --role arn:aws:iam::YOUR_ACCOUNT:role/lambda-execution-role \
     --handler index.lambda_handler \
     --zip-file fileb://heic-converter.zip \
     --timeout 30 \
     --memory-size 512
   ```

3. **Create Function URL:**

   ```bash
   aws lambda create-function-url-config \
     --function-name heic-converter \
     --auth-type NONE \
     --cors '{
       "AllowOrigins": ["*"],
       "AllowMethods": ["POST"],
       "AllowHeaders": ["Content-Type"],
       "MaxAge": 86400
     }'
   ```

4. **Add permissions:**

   ```bash
   aws lambda add-permission \
     --function-name heic-converter \
     --statement-id FunctionURLAllowPublicAccess \
     --action lambda:InvokeFunctionUrl \
     --principal "*" \
     --function-url-auth-type NONE
   ```

### Option 3: Container Image (For Large Files)

1. **Create Dockerfile:**

   ```dockerfile
   FROM public.ecr.aws/lambda/python:3.11

   # Install dependencies
   COPY requirements.txt ${LAMBDA_TASK_ROOT}/
   RUN pip install -r requirements.txt

   # Copy function code
   COPY index.py ${LAMBDA_TASK_ROOT}/

   # Set handler
   CMD ["index.lambda_handler"]
   ```

2. **Build and push:**

   ```bash
   aws ecr create-repository --repository-name heic-converter
   docker build -t heic-converter .
   docker tag heic-converter:latest YOUR_ACCOUNT.dkr.ecr.REGION.amazonaws.com/heic-converter:latest
   aws ecr get-login-password --region REGION | docker login --username AWS --password-stdin YOUR_ACCOUNT.dkr.ecr.REGION.amazonaws.com
   docker push YOUR_ACCOUNT.dkr.ecr.REGION.amazonaws.com/heic-converter:latest
   ```

3. **Create Lambda from container:**

   ```bash
   aws lambda create-function \
     --function-name heic-converter \
     --package-type Image \
     --code ImageUri=YOUR_ACCOUNT.dkr.ecr.REGION.amazonaws.com/heic-converter:latest \
     --role arn:aws:iam::YOUR_ACCOUNT:role/lambda-execution-role \
     --timeout 30 \
     --memory-size 1024
   ```

## Alternative: Use CloudConvert API

If you prefer not to manage a Lambda function:

1. **Sign up for CloudConvert:** <https://cloudconvert.com/>
2. **Get API key:** <https://cloudconvert.com/dashboard/api/v2/keys>
3. **Update n8n HTTP Request node:**

   ```json
   {
     "url": "https://api.cloudconvert.com/v2/convert",
     "method": "POST",
     "headers": {
       "Authorization": "Bearer YOUR_API_KEY"
     },
     "body": {
       "tasks": {
         "import-heic": {
           "operation": "import/upload"
         },
         "convert-to-jpeg": {
           "operation": "convert",
           "input": "import-heic",
           "output_format": "jpg",
           "quality": 95
         },
         "export-jpeg": {
           "operation": "export/url",
           "input": "convert-to-jpeg"
         }
       }
     }
   }
   ```

**Note:** CloudConvert has free tier limits. Check pricing at <https://cloudconvert.com/pricing>

## Configuration in n8n

Set the `HEIC_CONVERTER_URL` environment variable:

```bash
# For Lambda
export HEIC_CONVERTER_URL=https://your-lambda-url.lambda-url.us-east-1.on.aws/

# For CloudConvert
export HEIC_CONVERTER_URL=https://api.cloudconvert.com/v2/convert
```

## Testing

Test the Lambda function:

```bash
# Create test HEIC file (from iPhone)
curl -X POST \
  -H "Content-Type: application/octet-stream" \
  --data-binary "@test.heic" \
  https://your-lambda-url.lambda-url.us-east-1.on.aws/ \
  -o converted.jpg
```

## Cost Estimate

**AWS Lambda (Recommended):**

- 512MB memory, 5-second execution
- $0.0000000083 per ms = ~$0.0000415 per image
- Free tier: 1M requests/month + 400,000 GB-seconds

**CloudConvert:**

- Free tier: 25 conversions/day
- Paid: $0.001 per conversion (1 conversion = 1 image)

## Troubleshooting

### Error: "Unable to import module 'index'"

- Ensure `pillow-heif` is installed in the Lambda environment
- Try using container image deployment for better compatibility

### Error: "Task timed out after 3.00 seconds"

- Increase Lambda timeout to 30 seconds
- Increase memory to 512MB or higher

### Error: "Memory limit exceeded"

- Increase Lambda memory to 1024MB
- Large HEIC files may require more memory

## Security Considerations

- **Authentication:** Add API key authentication if exposing publicly
- **Rate limiting:** Consider adding throttling to prevent abuse
- **File size limits:** Lambda has 6MB request/response limit (use S3 for larger files)
- **VPC:** Place Lambda in VPC if accessing private resources
