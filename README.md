# Receipt Parser Workflow

An automated n8n workflow that processes receipts and invoices from Google Drive using **AWS Textract's AnalyzeExpense** feature, validates the extracted data, and stores it in Google Sheets with Slack notifications.

## ✅ Simple & Cost-Effective Solution

**This workflow uses only AWS Textract - no LLMs needed!**

- ✅ **AWS Textract AnalyzeExpense** - Purpose-built for receipts/invoices
- ✅ Automatically extracts: Date, Merchant, Total, Tax, Currency
- ✅ No OpenAI or other LLM costs
- ✅ Faster processing (~2-3 seconds per receipt)
- ✅ Higher accuracy for financial documents
- ✅ Works with n8n Cloud and self-hosted installations

## Overview

This workflow automates the entire receipt processing pipeline on a daily schedule:

1. **Polls** Google Drive folder daily at 10:00 AM for new files created since last check
2. **Downloads** each new receipt file
3. **Analyzes** the receipt using AWS Textract AnalyzeExpense (extracts structured fields)
4. **Validates** that required fields were extracted (Date, Merchant, Total)
5. **Stores** valid receipts in Google Sheets
6. **Notifies** via Slack (success or failure)
7. **Archives** processed files

## Prerequisites

### Required Services

- **n8n** instance (self-hosted or cloud)
- **Google Drive** with API access
- **Google Sheets** with API access
- **AWS Account** with access to AWS Textract
- **Slack** workspace with bot/app configured

### Required Credentials in n8n

1. **Google Drive API** - OAuth2 credentials for folder monitoring and file operations
2. **Google Sheets API** - OAuth2 credentials for spreadsheet access
3. **AWS Credentials** (Optional) - For Textract access
   - **IAM Role** (Recommended): Enable "Temporary credentials" in n8n AWS credential settings (for EC2/ECS)
   - **Access Keys**: Provide Access Key ID, Secret, and Region (for local/cloud)
4. **Slack API** - OAuth token for notifications

## Configuration

### Configuration via Environment Variables

The workflow uses environment variables directly throughout - no Set node needed! Each node reads from `$env.*` with sensible defaults:

| Environment Variable | Description | Default | Used For |
|---------------------|-------------|---------|----------|
| `RECEIPTS_UPLOAD_FOLDER_ID` | **Google Drive folder ID** | `1YxA4OR3Sk22I0OXR1Y5AuUNaYTXCJfDP` | **Trigger folder - REQUIRED** |
| `RECEIPTS_PROCESSED_FOLDER_ID` | **Google Drive folder ID for archived/processed files** | `1AoZtSrABAj2OeCVvU_n-UhVx6AOV3hve` | **Move operation** |
| `GOOGLE_SHEETS_ID` | Spreadsheet ID for storing data | `1l1bQajXByP9g3AZJzq8edW0Hm6yRlV6urslUFrinCZk` | Sheets append |
| `SLACK_CHANNEL` | Slack channel for notifications | `#receipts` | Notifications |

### How to Configure

**Option 1: Environment Variables (Recommended)**
Set these in your n8n instance environment or `.env` file:

```bash
# REQUIRED - Get these from your Google Drive folder URLs (see below for instructions)
RECEIPTS_UPLOAD_FOLDER_ID=1j0cdezXP8JFb5NO2wd92Q4fKlSfDTg_f       # Folder where you upload new receipts
RECEIPTS_PROCESSED_FOLDER_ID=1AoZtSrABAj2OeCVvU_n-UhVx6AOV3hve    # Folder where processed receipts are archived

# REQUIRED - Your Google Sheets spreadsheet ID (from the URL)
GOOGLE_SHEETS_ID=1l1bQajXByP9g3AZJzq8edW0Hm6yRlV6urslUFrinCZk

# OPTIONAL - Customize as needed
SLACK_CHANNEL=#finance-receipts
```

**Option 2: Edit Node Defaults**
Open individual nodes and change the default fallback values in expressions (e.g., change `|| '#receipts'` to your preferred default).

### Customizing the Poll Schedule

The workflow polls for new files **daily at 10:00 AM** by default. To change this:

1. Open the workflow in n8n
2. Click on the **"Watch for New Receipts"** trigger node
3. Modify the **Poll Times** settings:
   - **Every Day** at a specific time (e.g., 10:00 AM)
   - **Every Hour** for more frequent checks
   - **Every X Minutes** for testing
   - **Specific Days** (e.g., only weekdays)
   - **Multiple Times** per day (e.g., 9 AM and 6 PM)

The trigger automatically tracks which files it has already processed, so files are never processed twice.

### 🔑 Finding Google Drive Folder IDs (REQUIRED)

**You MUST set folder IDs for the workflow to work!**

To get your Google Drive folder ID:

1. **Open the folder** in Google Drive (in your web browser)
2. **Look at the URL** in your browser's address bar:

   ```
   https://drive.google.com/drive/folders/1abc123XYZ456def789
   ```

3. **Copy the ID** - everything after `/folders/`:

   ```
   1abc123XYZ456def789
   ```

4. **Set environment variables** (optional - defaults are already configured):

   ```bash
   # For your upload folder (where receipts are placed)
   RECEIPTS_UPLOAD_FOLDER_ID=1j0cdezXP8JFb5NO2wd92Q4fKlSfDTg_f

   # For your processed folder (where files are archived after processing)
   RECEIPTS_PROCESSED_FOLDER_ID=1AoZtSrABAj2OeCVvU_n-UhVx6AOV3hve
   ```

**Example:**
If your upload folder URL is:

```
https://drive.google.com/drive/folders/1a2b3c4d5e6f7g8h9i0
```

Then set:

```bash
RECEIPTS_UPLOAD_FOLDER_ID=1a2b3c4d5e6f7g8h9i0
```

### AWS Configuration

Configure AWS credentials in n8n:

1. Go to **Credentials** → **New** → **AWS**
2. Enter your AWS Access Key ID and Secret Access Key
3. The AWS Textract node will use these credentials
4. IAM roles can also be used if n8n is running on EC2/ECS

The AWS Textract node automatically handles region selection.

### Slack Channel Configuration

The workflow posts notifications to a Slack channel. You can configure the channel in two ways:

**Option 1: Environment Variable (Recommended)**

```bash
SLACK_CHANNEL=#my-receipts-channel
```

**Option 2: Edit Workflow**
Edit the channel parameter in both Slack nodes:

```json
"channel": "={{$env.SLACK_CHANNEL || '#your-channel'}}"
```

## Parsed Fields

The workflow extracts and validates the following fields from receipts:

- **Date** - Transaction date
- **Merchant** - Merchant/vendor name
- **Total_Amount** - Total amount paid
- **Currency** - Currency code (USD, EUR, etc.)
- **Tax_Amount** - Tax amount
- **Category** - Expense category

All fields are required for a receipt to be considered valid.

## Workflow Behavior

### Success Path

When a receipt is successfully processed:

1. Data is appended to Google Sheets
2. Success notification sent to Slack with receipt details
3. Original file is moved to processed folder
4. Image file is deleted from original location

### Failure Path

When a receipt fails validation (missing required fields):

1. Failure notification sent to Slack with file ID
2. Original file is moved to processed folder
3. Image file is deleted from original location

## Installation

### Step 1: Import the Workflow

1. **Import the workflow**

   ```bash
   # In n8n UI: Import from file
   # Select: workflow.json
   ```

### Step 2: Configure Credentials

In n8n, add the following credentials:

1. **Google Drive OAuth2** - For folder monitoring and file operations
2. **Google Sheets OAuth2** - For spreadsheet access
3. **AWS Credentials** (Required) - For Textract OCR:
   - **Option A: IAM Role** (Recommended for EC2/ECS/Kubernetes):
     1. In n8n: **Settings** → **Credentials** → **Add Credential** → **AWS**
     2. Give it a name (e.g., "AWS IAM Role")
     3. Select **"Temporary Security Credentials"**
     4. Leave all fields empty (n8n will use the instance/pod IAM role)
     5. Click **Save**
     6. Ensure your EC2/ECS/Kubernetes pod has an IAM role with Textract permissions
   - **Option B: Access Keys** (For local/cloud deployments):
     1. In n8n: **Settings** → **Credentials** → **Add Credential** → **AWS**
     2. Give it a name (e.g., "AWS Access Keys")
     3. Enter your **Access Key ID** and **Secret Access Key**
     4. Specify the **Region** (e.g., `us-east-1`)
     5. Click **Save**
4. **Slack API** - OAuth token or bot token

**⚠️ CRITICAL**: After importing the workflow, verify credentials are assigned to each node:

- **AWS Textract node** → Pre-configured with credential ID `usPYoD4A1pnb5sfw`
  - If this credential exists in your n8n instance, it will work automatically
  - To use a different AWS credential: Open the AWS Textract node, select your credential from the dropdown, click **Execute Node** once to test, then **Save** the workflow
  - **Common Issue**: If you get "Node does not have any credentials set" error when running the workflow, the credential ID doesn't exist in your instance. Follow the steps above to assign your AWS credential
- **Google Drive/Sheets nodes** → Assign your OAuth2 credentials
- **Slack node** → Assign your Slack API credential

### Step 3: Update Workflow Parameters

Edit these parameters in the workflow nodes:

- **Google Drive Trigger** - Set your upload folder path (default: `receipts-upload`)
- **Google Sheets Append** - Set your spreadsheet ID via `GOOGLE_SHEETS_ID` env variable
- **Move to Processed Folder** - Set your processed folder ID
- **Slack Notifications** - Configure channel via environment variable (optional)

### Step 4: Set Environment Variables (Optional)

In your n8n instance, optionally set:

- `SLACK_CHANNEL` - Your desired Slack channel (default: `#receipts`)

### Step 5: Activate the Workflow

- Toggle the workflow to "Active" in the n8n UI

## Testing

### Manual Test (Recommended First)

1. **Upload a test receipt** to your configured Google Drive folder
2. **Click "Execute Workflow"** button in n8n (don't wait for cron)
3. **Monitor the execution** in n8n's execution log
4. **Check Google Sheets** for the parsed data
5. **Verify Slack notification** in your configured channel

### Scheduled Test

1. **Upload a test receipt** to your configured Google Drive folder
2. **Wait for the next scheduled run** (check "Schedule Daily Check" node for time)
3. **Check n8n executions** to verify it ran automatically
4. **Verify results** in Google Sheets and Slack

### Notes

- The workflow only processes files from the **last 24 hours**
- If testing with old files, they won't be processed (by design)
- You can temporarily adjust the filter in "Filter New Files (Last 24h)" node for testing
- Use n8n's "Execute Workflow" button to test immediately without waiting for cron

## Troubleshooting

### Common Issues

**No Files Being Processed**

- Check that files were uploaded in the last 24 hours
- Verify the Google Drive folder name matches configuration
- Ensure files are images (jpg, png, etc.) not PDFs or other formats
- Check n8n execution log for "No new files found" message
- Temporarily increase time window in "Filter New Files (Last 24h)" node for testing

**Cron Schedule Not Running**

- Verify workflow is "Active" (toggle in n8n UI)
- Check the cron expression in "Schedule Daily Check" node
- View execution history to see past runs
- Test with "Execute Workflow" button first

**AWS Textract Node Fails**

- Ensure AWS credentials are configured in n8n
- Verify your AWS account has Textract permissions
- Check that the binary data is being passed correctly from Google Drive
- AWS region is automatically handled by the node

**Move to Processed Folder - 404 Error**

- **Verify folder exists**: Open the folder URL `https://drive.google.com/drive/folders/1AoZtSrABAj2OeCVvU_n-UhVx6AOV3hve`
- **Check permissions**: Ensure your Google OAuth credential has access to BOTH the upload and processed folders
- **Share folder**: If the folder is in a different account, share it with the email associated with your OAuth credentials
- **Update folder ID**: Set the correct `RECEIPTS_PROCESSED_FOLDER_ID` environment variable
- **Test manually**: Try updating a file in Google Drive UI to confirm folder access

**Google Drive Trigger Not Firing**

- Verify Google Drive OAuth2 credentials are valid
- Check folder path spelling and permissions
- Ensure workflow is activated

**Slack Notifications Not Sending**

- Verify Slack API credentials are configured
- Check channel name format (should include # prefix)
- Ensure bot has permission to post to the channel

**Validation Always Failing**

- Check OpenAI response format in execution log
- Review extracted text quality from Textract
- Verify required field names match exactly (Date, Merchant, etc.)
- Ensure OpenAI is returning valid JSON (check temperature and prompt)

## Customization

### Adding More Fields

To extract additional fields from receipts:

1. Update the **OpenAI Parse Receipt** node's prompt (in the JSON body's `messages[0].content` field) to request more fields
2. Modify the **Validate Parsed Data** node to include new required fields in the array
3. Update the **Google Sheets Append** node to add more columns
4. Adjust the **Slack Notification** message template

### Changing the LLM Model

Edit the **OpenAI Parse Receipt** node's JSON body and change the `model` field:

**Available OpenAI Models:**

- `gpt-4o-mini` (default) - Fast, cost-effective, excellent for structured data
- `gpt-4o` - More capable, higher cost
- `gpt-4-turbo` - Previous generation, still very capable
- `gpt-3.5-turbo` - Cheapest option, may have lower accuracy

You can also adjust `temperature` in the JSON body (default: 0.1 for consistency).

### Custom Validation Rules

Modify the validation logic in the **Validate Parsed Data** node:

```javascript
// Add custom validation
if (parsedData.Total_Amount < 0) isValid = false;
if (parsedData.Date > new Date()) isValid = false;
```

## Architecture

```
Watch for New Receipts (Google Drive Trigger - polls daily at 10:00 AM)
    ↓ Uses $env.RECEIPTS_UPLOAD_FOLDER_ID
    ↓
Download File (triggered for each new file found)
    ↓
AWS Textract Node (OCR extraction)
    ↓
Prepare Text for Parsing
    ↓
OpenAI Parse Receipt (GPT-4o-mini)
    ↓
Validate Parsed Data
    ↓
IF Valid? ──┬── YES → Google Sheets Append ($env.GOOGLE_SHEETS_ID)
            │         Slack Success Notification ($env.SLACK_CHANNEL)
            │         Move to Processed Folder ($env.RECEIPTS_PROCESSED_FOLDER_ID)
            │         Delete Original Image
            │
            └── NO  → Slack Failure Notification ($env.SLACK_CHANNEL)
                      Move to Processed Folder ($env.RECEIPTS_PROCESSED_FOLDER_ID)
                      Delete Original Image
```

### Key Features

- **Scheduled Polling**: Checks daily at 10:00 AM for new files in the receipts folder
- **Folder Monitoring**: Watches `RECEIPTS_UPLOAD_FOLDER_ID` for newly created files
- **Automatic Tracking**: Only processes files created since last check (no reprocessing)
- **Batch Processing**: Processes all new receipts found in a single run
- **Direct Environment Variables**: All settings use `$env.*` directly - simple and transparent

## Security Considerations

- **Store all credentials in n8n's credential manager** - Never hardcode API keys
- **AWS IAM roles** (Recommended) - The workflow uses IAM roles by default when running on EC2/ECS/Kubernetes. No access keys needed!
- **Google Drive permissions** - Restrict API access to specific folders only
- **Slack bot tokens** - Use tokens with minimal required permissions
- **Data privacy** - Receipt data is sent to AWS Textract for processing
- **Google Sheets encryption** - Enable encryption at rest for sensitive financial data

### Setting Up AWS IAM Role (Recommended)

If your n8n instance runs on **EC2, ECS, or Kubernetes**, you can use IAM roles for secure, credential-free AWS access:

#### Step 1: Create IAM Role with Textract Permissions

Create an IAM policy with these permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "textract:DetectDocumentText",
        "textract:AnalyzeExpense",
        "textract:AnalyzeDocument"
      ],
      "Resource": "*"
    }
  ]
}
```

#### Step 2: Attach Role to Your Instance/Pod

- **EC2**: Attach the IAM role to your EC2 instance
- **ECS**: Attach the IAM role to your ECS task definition
- **Kubernetes**: Use IRSA (IAM Roles for Service Accounts) or associate IAM role with the node

#### Step 3: Configure n8n AWS Credential

1. In n8n: **Settings** → **Credentials** → **AWS**
2. Select **"Temporary Security Credentials"**
3. Leave all fields **empty**
4. n8n will automatically use the instance/pod IAM role

### Required AWS IAM Permissions

If using **access keys instead of IAM roles**, ensure your IAM user has these permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "textract:DetectDocumentText",
        "textract:AnalyzeExpense",
        "textract:AnalyzeDocument"
      ],
      "Resource": "*"
    }
  ]
}
```

## License

This workflow is provided as-is for automation purposes.

## Support

For issues or questions, please refer to:

- [n8n Documentation](https://docs.n8n.io/)
- [n8n AWS Textract Node](https://docs.n8n.io/integrations/builtin/app-nodes/n8n-nodes-base.awstextract/)
- [n8n OpenAI Node](https://docs.n8n.io/integrations/builtin/cluster-nodes/root-nodes/n8n-nodes-base.openai/)
- [AWS Textract Documentation](https://docs.aws.amazon.com/textract/)
- [OpenAI API Documentation](https://platform.openai.com/docs/)
